import Foundation
import Testing

@testable import CountingCore

struct CountingTests {
  let now = Date(timeIntervalSince1970: 1_797_023_100)
  let calendar = Calendar(identifier: .gregorian)

  @Test func hiLoTableAndBalance() {
    #expect(Rank.allCases.map(\.value) == [-1, 1, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1, -1])
    #expect(Set(Card.deck).count == 52)
    #expect(Card.deck.reduce(0) { $0 + $1.rank.value } == 0)
    #expect(Study().drill.questions.prefix(3).map(\.total) == [1, -1, 0])
  }

  @Test(arguments: Mode.allCases, Settings.SetSize.allCases)
  func aDealHasExactlyOneCorrectChoice(_ mode: Mode, _ size: Settings.SetSize) {
    var settings = Settings()
    settings.setSize = size
    var rng = SystemRandomNumberGenerator()
    for length in Settings.SequenceSize.allCases {
      settings.sequenceSize = length
      let drill = Drill.deal(mode, settings: settings, using: &rng)
      #expect(drill.valid)
      #expect(drill.questions.count == size.rawValue)
      for q in drill.questions {
        #expect(q.choices.filter { $0 == q.total }.count == 1)
        #expect(q.choices == q.choices.sorted())
        #expect(q.cards.count == (mode == .sequence ? length.rawValue : (mode == .pair ? 2 : 1)))
      }
    }
  }

  @Test func totalsAtBothExtremes() {
    var rng = SystemRandomNumberGenerator()
    for rank in [Rank.two, .king] {
      let cards = Card.deck.filter { $0.rank.value == rank.value }.prefix(10)
      let q = Question(cards: Array(cards), using: &rng)
      #expect(q.valid(for: .sequence))
      #expect(q.total == 10 * rank.value)
    }
  }

  @Test func invalidAndDuplicateInputDoesNotAffectScores() throws {
    var study = Study()
    study.next()
    study.submit(-2, now: now)
    #expect(study.total.attempts == 0)
    study.submit(1, now: now)
    study.submit(-1, now: now)
    #expect(study.total.attempts == 1)
    #expect(study.total.percent == 100)
    #expect(study.drill.correct)
    let restored = try Study.decode(study.encoded())
    #expect(restored == study)
    study.next()
    study.next()
    #expect(study.drill.index == 1)
  }

  @Test func replayDoesNotRevealAnswerOrLoseProgress() throws {
    var study = Study()
    study.select(.sequence)
    study.submit(study.drill.question.total, now: now)
    #expect(study.total.attempts == 0)
    study.reveal()
    let partial = study.drill
    study.select(.pair)
    study.select(.sequence)
    #expect(study.drill == partial)
    #expect(try Study.decode(study.encoded()) == study)
    for _ in 0..<20 { study.reveal() }
    #expect(study.drill.shown == 5)
    #expect(study.drill.ready)
    study.replay()
    #expect(study.drill.shown == 1)
    #expect(study.drill.ready == false)
    for _ in 0..<4 { study.reveal() }
    study.submit(study.drill.question.total, now: now)
    study.replay()
    #expect(study.drill.shown == 5)
    study.next()
    #expect(study.drill.shown == 1)
    #expect(study.drill.index == 1)
  }

  @Test func endOfSetAndReview() throws {
    var study = Study()
    for index in 0..<10 {
      study.submit(index == 2 ? -1 : study.drill.question.total, now: now)
      study.next()
    }
    let complete = study.drill
    #expect(complete.complete)
    #expect(complete.score == 9)
    #expect(study.best == 7)
    #expect(study.total.percent == 90)
    #expect(study.pending(.single) == 1)
    study.submit(0, now: now)
    #expect(study.total.attempts == 10)
    study.beginReview(.single, thisSetOnly: true)
    #expect(study.drill.question.cards.first?.rank == .eight)
    #expect(study.drill.isReview)
    study.submit(0, now: now)
    #expect(study.pending(.single) == 0)
    #expect(try Study.decode(study.encoded()) == study)
    study.next()
    #expect(study.drill.complete)
    study.endReview()
    #expect(study.drill == complete)
    study.restart()
    #expect(study.drill.index == 0)
    #expect(study.total.attempts == 11)
  }

  @Test(arguments: Mode.allCases)
  func fullSetAndPersistedReview(_ mode: Mode) throws {
    var study = Study()
    study.settings.sequenceSize = .ten
    study.settings.setSize = .long
    study.select(mode)
    study.restart()
    for _ in 0..<20 {
      if mode == .sequence { for _ in 1..<10 { study.reveal() } }
      let q = study.drill.question
      let wrong = try #require(q.choices.first { $0 != q.total })
      study.submit(wrong, now: now)
      study.next()
    }
    #expect(study.drill.complete)
    #expect(study.drill.score == 0)
    study.beginReview(mode)
    #expect(study.drill.questions.count == study.pending(mode))
    #expect(try Study.decode(study.encoded()) == study)
  }

  @Test func weekFillsDaysWithoutPracticeAndRollsOver() throws {
    var study = Study()
    let start = try #require(calendar.date(byAdding: .day, value: -6, to: now))
    study.submit(1, now: start, calendar: calendar)
    study.next()
    study.submit(1, now: now, calendar: calendar)
    let week = study.week(ending: now, calendar: calendar)
    #expect(week.map(\.score.attempts) == [1, 0, 0, 0, 0, 0, 1])
    #expect(week.map(\.score.hits) == [1, 0, 0, 0, 0, 0, 0])
    #expect(study.score(for: .pair).attempts == 0)
  }

  @Test func runningTotalsShowEachChange() {
    var study = Study()
    study.select(.pair)
    #expect(study.drill.question.runningTotals == [-1, 0])
    study.select(.sequence)
    #expect(study.drill.question.runningTotals == [1, 0, 0, 1, 2])
    #expect(study.drill.question.total == study.drill.question.runningTotals.last)
  }

  @Test func damagedFileFailsSafely() throws {
    #expect(throws: (any Error).self) { try Study.decode(Data([1, 3])) }
    let data = try Study().encoded()
    var plist = try #require(
      PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    plist["practice"] = []
    let invalid = try PropertyListSerialization.data(
      fromPropertyList: plist, format: .binary, options: 0)
    #expect(throws: (any Error).self) { try Study.decode(invalid) }
  }
}
