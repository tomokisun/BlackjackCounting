import XCTest

@MainActor
final class TrainingUITests: XCTestCase {
  private let app = XCUIApplication()

  private func launch(ja: Bool = false, save: Bool = false, extra: [String] = []) {
    continueAfterFailure = false
    app.launchArguments =
      ["-ui-test", "-AppleLanguages", ja ? "(ja)" : "(en)", "-AppleLocale", ja ? "ja_JP" : "en_US"]
      + extra
    if save { app.launchEnvironment["COUNTING_TEST_ID"] = UUID().uuidString }
    app.launch()
  }

  private func tap(_ id: String, file: StaticString = #filePath, line: UInt = #line) {
    let button = app.buttons[id].firstMatch
    XCTAssertTrue(
      button.exists || button.waitForExistence(timeout: 5), "Missing \(id)", file: file, line: line)
    XCTAssertTrue(button.isHittable, "Cannot tap \(id)", file: file, line: line)
    button.tap()
  }

  private func shot(_ name: String) async throws {
    try await Task.sleep(for: .milliseconds(580))
    let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    screenshot.name = name
    screenshot.lifetime = .keepAlways
    add(screenshot)
  }

  func testPracticeAndReview() async throws {
    launch()
    for choice in [1, -1, 1, 1, -1, 0, 1, -1, 1, -1] {
      tap("answer-\(choice)")
      tap("next")
    }
    try await shot("results")
    XCTAssertTrue(app.buttons["new-set"].isHittable)
    tap("retry")
    tap("answer-0")
    tap("next")
    XCTAssertFalse(app.buttons["retry"].exists)
    tap("return")
    tap("new-set")
    XCTAssertTrue(app.buttons["answer-0"].waitForExistence(timeout: 3))
  }

  func testSavedState() {
    launch(ja: true, save: true)
    tap("answer--1")
    tap("mode-sequence")
    tap("reveal")
    app.terminate()
    app.launch()
    XCTAssertTrue(app.staticTexts["カード 2 / 5"].waitForExistence(timeout: 5))
    tap("mode-single")
    tap("next")
    tap("練習記録")
    tap("progress-single")
    tap("answer-1")
    tap("next")
    tap("return")
    XCTAssertTrue(app.buttons["answer--1"].waitForExistence(timeout: 4))
  }

  func testGuideAndSettings() async throws {
    launch()
    tap("Guide")
    tap("example-0")
    XCTAssertTrue(app.staticTexts["0 + 1 = +1"].exists)
    tap("Practice")
    tap("settings")
    try await shot("settings")
    let control = app.switches["auto"].firstMatch
    control.coordinate(withNormalizedOffset: CGVector(dx: 0.88, dy: 0.5)).tap()
    tap("done")
    tap("answer-1")
    XCTAssertTrue(app.buttons["answer--1"].waitForExistence(timeout: 4))
    tap("answer-1")
    XCTAssertTrue(app.buttons["next"].waitForExistence(timeout: 4))
  }

  func testLandscape() async throws {
    launch(ja: true)
    XCUIDevice.shared.orientation = .landscapeLeft
    defer { XCUIDevice.shared.orientation = .portrait }
    try await shot("landscape")
    tap("answer-1")
    tap("next")
    tap("mode-pair")
    try await shot("landscape-pair")
    tap("answer-0")
    tap("next")
  }

  func testAccessibilitySize() async throws {
    launch(extra: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
    try await shot("large")
    if !app.buttons["answer-1"].isHittable { app.swipeUp() }
    tap("answer-1")
    if !app.buttons["next"].isHittable { app.swipeUp() }
    tap("next")
  }

  func testTimedSequence() async throws {
    launch()
    tap("mode-sequence")
    tap("settings")
    tap("pace")
    tap("0.8 seconds")
    tap("done")
    tap("reveal")
    let position = app.staticTexts["sequence-position"].firstMatch
    XCTAssertTrue(position.wait(for: \.label, toEqual: "Card 2 / 5", timeout: 3))
    tap("Guide")
    try await Task.sleep(for: .seconds(2))
    tap("Practice")
    XCTAssertTrue(app.buttons["reveal"].waitForExistence(timeout: 3))
    XCTAssertEqual(app.buttons["reveal"].label, "Resume")
    tap("reveal")
    XCTAssertTrue(app.buttons["answer-2"].waitForExistence(timeout: 6))
    tap("answer-2")
    tap("next")
    XCTAssertEqual(position.label, "Card 1 / 5")
  }

  func testHintsAndManyMistakes() async throws {
    launch()
    tap("hints")
    XCTAssertFalse(app.buttons["answer-1"].label.contains("2 3 4"))
    for choice in [0, 1, 1, 0, 0, -1, -1, 0, -1, 1] {
      tap("answer-\(choice)")
      tap("next")
    }
    try await shot("many")
    XCTAssertTrue(app.buttons["retry"].isHittable)
    tap("expand")
    app.swipeUp()
    tap("retry")
    XCTAssertTrue(app.buttons["end-review"].waitForExistence(timeout: 3))
    tap("end-review")
    XCTAssertTrue(app.buttons["new-set"].exists)
  }

  func testEnglishStore() async throws { try await capturePractice(ja: false) }
  func testJapaneseStore() async throws { try await capturePractice(ja: true) }

  func testChangingLengthsAndErase() async throws {
    launch(save: true)
    tap("answer--1")
    tap("settings")
    app.segmentedControls.firstMatch.buttons["5"].tap()
    tap("card-count")
    tap("10")
    tap("done")
    tap("mode-sequence")
    XCTAssertTrue(app.staticTexts["Card 1 / 10"].exists)
    XCTAssertTrue(app.otherElements["position"].label.contains("1 / 5"))
    for _ in 1...9 { tap("reveal") }
    tap("answer-0")
    try await shot("ten")
    tap("next")
    tap("settings")
    app.collectionViews.firstMatch.swipeUp()
    tap("erase")
    tap("Cancel")
    tap("done")
    XCTAssertTrue(app.staticTexts["Card 1 / 10"].exists)
    XCTAssertTrue(app.otherElements["position"].label.contains("2 / 5"))
    tap("settings")
    app.collectionViews.firstMatch.swipeUp()
    tap("erase")
    tap("Erase")
    XCTAssertTrue(app.buttons["answer-1"].waitForExistence(timeout: 4))
    app.terminate()
    app.launch()
    tap("Progress")
    XCTAssertTrue(app.buttons["Start practice"].waitForExistence(timeout: 3))
  }

  // This is the same exercise as a new install, with time to read each screen in the recording.
  func testPreviewEnglish() async throws { try await walkthrough(ja: false) }
  func testPreviewJapanese() async throws { try await walkthrough(ja: true) }

  private func walkthrough(ja: Bool) async throws {
    launch(ja: ja)
    XCTAssertTrue(app.buttons["answer-1"].waitForExistence(timeout: 5))
    print("Preview start", Date().timeIntervalSince1970)
    func pause(_ ms: Int) async throws { try await Task.sleep(for: .milliseconds(ms)) }
    try await pause(1900)
    tap("answer-1")
    try await pause(1150)
    tap("next")
    try await pause(1200)
    tap("answer--1")
    try await pause(950)
    tap("mode-pair")
    try await pause(1700)
    tap("answer-0")
    try await pause(1600)
    tap("mode-sequence")
    try await pause(1050)
    for _ in 1...4 {
      tap("reveal")
      try await pause(460)
    }
    try await pause(750)
    tap("answer-2")
    try await pause(2050)
    tap(ja ? "覚え方" : "Guide")
    try await pause(1200)
    tap("example-0")
    try await pause(600)
    tap("example-1")
    try await pause(600)
    tap("example-2")
    try await pause(1400)
    tap(ja ? "練習記録" : "Progress")
    try await pause(2700)
    print("Preview end", Date().timeIntervalSince1970)
  }

  private func capturePractice(ja: Bool) async throws {
    let code = ja ? "ja" : "en"
    launch(ja: ja)
    XCTAssertTrue(app.buttons["answer-1"].waitForExistence(timeout: 5))
    try await shot(code + "-01-single")
    tap("answer-1")
    tap("next")
    try await shot(code + "-king")
    tap("answer--1")
    tap("next")
    tap("answer-1")
    try await shot(code + "-wrong")
    tap("next")
    tap("mode-pair")
    try await shot(code + "-02-pair")
    tap("answer-0")
    try await shot(code + "-pair-correct")
    tap("mode-sequence")
    for _ in 1...4 { tap("reveal") }
    try await shot(code + "-sequence")
    tap("replay")
    for _ in 1...4 { tap("reveal") }
    tap("answer-2")
    try await shot(code + "-03-breakdown")
    tap(ja ? "覚え方" : "Guide")
    try await shot(code + "-04-guide")
    tap(ja ? "練習" : "Practice")
    tap("mode-single")
    for choice in [1, -1, 0, 1, -1, 1, -1] {
      tap("answer-\(choice)")
      tap("next")
    }
    try await shot(code + "-05-retry")
    tap(ja ? "練習記録" : "Progress")
    try await shot(code + "-06-progress")
    tap("progress-single")
    tap("answer-0")
    tap("next")
    XCTAssertTrue(app.buttons["return"].waitForExistence(timeout: 4))
  }
}
