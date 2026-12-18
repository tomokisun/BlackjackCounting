import Foundation

public struct Score: Equatable, Codable, Sendable {
  public private(set) var attempts = 0
  public private(set) var hits = 0
  public var percent: Int {
    attempts == 0 ? 0 : Int((100 * Double(hits) / Double(attempts)).rounded())
  }

  public init() {}
  mutating func add(_ correct: Bool) {
    attempts += 1
    if correct { hits += 1 }
  }
}

public struct PracticeDay: Equatable, Codable, Sendable {
  public let date: Date
  public var score = Score()
}

/// Each mode keeps its own question and feedback. A temporary review never consumes that progress.
public struct Study: Equatable, Codable, Sendable {
  public var settings = Settings()
  public private(set) var mode = Mode.single
  public private(set) var total = Score()
  public private(set) var best = 0
  public private(set) var days = [PracticeDay]()
  private var scores = [Mode: Score]()
  private var practice: [Mode: Drill] = [.single: .introduction]
  private var review: Drill?
  private var mistakes = [Mode: [Question]]()

  public init() {}

  public private(set) var drill: Drill {
    get { review ?? practice[mode]! }
    set {
      if newValue.isReview { review = newValue } else { practice[mode] = newValue }
    }
  }

  public func score(for mode: Mode) -> Score { scores[mode] ?? Score() }
  public func pending(_ mode: Mode) -> Int { mistakes[mode]?.count ?? 0 }

  public mutating func select(_ mode: Mode) {
    self.mode = mode
    review = nil
    if practice[mode] == nil {
      var generator = SystemRandomNumberGenerator()
      practice[mode] = .deal(mode, settings: settings, introduction: true, using: &generator)
    }
  }

  public mutating func restart() {
    var generator = SystemRandomNumberGenerator()
    review = nil
    practice[mode] = .deal(mode, settings: settings, using: &generator)
  }

  public mutating func beginReview(_ mode: Mode, thisSetOnly: Bool = false) {
    let cards = thisSetOnly && drill.mode == mode ? drill.misses : mistakes[mode] ?? []
    guard !cards.isEmpty else { return }
    select(mode)
    review = Drill(mode: mode, questions: cards, review: true)
  }

  public mutating func endReview() { review = nil }
  public mutating func reveal() { drill.reveal() }
  public mutating func replay() { drill.replay() }
  public mutating func next() { drill.next() }

  public mutating func submit(_ choice: Int, now: Date, calendar: Calendar = .current) {
    guard drill.ready, drill.question.choices.contains(choice) else { return }
    drill.submit(choice)
    let correct = drill.correct
    total.add(correct)
    scores[mode, default: Score()].add(correct)
    best = max(best, drill.streak)
    let today = calendar.startOfDay(for: now)
    if let index = days.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
      days[index].score.add(correct)
    } else {
      var day = PracticeDay(date: today)
      day.score.add(correct)
      days.append(day)
      days = Array(days.suffix(30))
    }
    // Suit does not change a Hi-Lo value. Equivalent ranks clear the same missed question.
    let question = drill.question
    let ranks = question.cards.map(\.rank)
    var pending = mistakes[mode] ?? []
    pending.removeAll { $0.cards.map(\.rank) == ranks }
    if !correct { pending.append(question) }
    mistakes[mode] = Array(pending.suffix(30))
  }

  public func week(ending date: Date, calendar: Calendar = .current) -> [PracticeDay] {
    (-6...0).compactMap { offset in
      guard
        let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: date))
      else { return nil }
      return days.first { calendar.isDate($0.date, inSameDayAs: day) } ?? PracticeDay(date: day)
    }
  }

  public func encoded() throws -> Data {
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .binary
    return try encoder.encode(self)
  }

  public static func decode(_ data: Data) throws -> Self {
    let value = try PropertyListDecoder().decode(Self.self, from: data)
    guard value.practice[value.mode] != nil,
      value.practice.allSatisfy({ $1.valid && !$1.isReview && $1.mode == $0 }),
      value.mistakes.allSatisfy({ mode, group in
        group.count <= 30 && group.allSatisfy { $0.valid(for: mode) }
      }),
      value.review.map({ $0.valid && $0.isReview && $0.mode == value.mode }) ?? true
    else { throw CocoaError(.fileReadCorruptFile) }
    return value
  }
}
