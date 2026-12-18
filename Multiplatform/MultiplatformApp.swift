import CountingCore
import SwiftUI

@main
struct CountingApp: App {
  @StateObject private var model = TrainingModel()

  var body: some Scene {
    WindowGroup {
      TabView(selection: $model.tab) {
        Practice()
          .tag(Tab.practice)
          .tabItem {
            Label("Practice", systemImage: "rectangle.portrait.on.rectangle.portrait.angled")
          }
        Guide()
          .tag(Tab.guide)
          .tabItem { Label("Guide", systemImage: "book.closed.fill") }
        Progress()
          .tag(Tab.progress)
          .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
      }
      .environmentObject(model)
      .preferredColorScheme(.dark)
      .tint(Ink.mint)
      .alert("Couldn’t open your practice data", isPresented: $model.readFailed) {
        Button("OK", role: .cancel) {}
      } message: {
        Text("You can practice now. New activity will replace the unreadable file.")
      }
      .alert("Progress couldn’t be saved", isPresented: $model.writeFailed) {
        Button("OK", role: .cancel) {}
      } message: {
        Text(
          "Your practice is still available in this session. Check the free space on your iPhone.")
      }
    }
  }
}

enum Tab { case practice, guide, progress }

@MainActor
final class TrainingModel: ObservableObject {
  @Published var tab = Tab.practice
  @Published var writeFailed = false
  @Published var readFailed = false
  @Published var study: Study {
    didSet { save() }
  }
  private let url: URL?
  private let writer = StudyWriter()
  private var revision = 0

  init() {
    let base = URL.applicationSupportDirectory
    var saveURL: URL? = base.appending(path: "counting-v1.plist")
    #if DEBUG
      if CommandLine.arguments.contains("-ui-test") {
        if let name = ProcessInfo.processInfo.environment["COUNTING_TEST_ID"],
          let id = UUID(uuidString: name)
        {
          saveURL = base.appending(path: "ui-\(id).plist")
        } else {
          saveURL = nil
        }
      }
    #endif
    url = saveURL
    if let url {
      do {
        study = try Study.decode(Data(contentsOf: url))
      } catch CocoaError.fileReadNoSuchFile {
        study = Study()
      } catch {
        study = Study()
        readFailed = true
      }
    } else {
      study = Study()
    }
  }

  private func save() {
    guard let url else { return }
    revision += 1
    Task { [revision, study] in
      do { try await writer.save(study, revision: revision, url: url) } catch { writeFailed = true }
    }
  }

  func answer(_ choice: Int) {
    guard study.drill.ready else { return }
    study.submit(choice, now: Date())
    if study.settings.haptics {
      UINotificationFeedbackGenerator().notificationOccurred(
        study.drill.correct ? .success : .warning)
    }
  }

  func select(_ mode: Mode) {
    study.select(mode)
    tab = .practice
  }

  func review(_ mode: Mode) {
    study.beginReview(mode)
    tab = .practice
  }
}

private actor StudyWriter {
  private var last = 0

  func save(_ study: Study, revision: Int, url: URL) throws {
    guard revision > last else { return }
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try study.encoded().write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])
    last = revision
  }
}
