import Foundation

public struct Drill: Equatable, Codable, Sendable, Identifiable {
  public let id: UUID
  public let mode: Mode
  public let questions: [Question]
  public let isReview: Bool
  public private(set) var answers: [Int] = []
  public private(set) var showingAnswer = false
  public private(set) var shown = 1

  public var index: Int { min(answers.count - (showingAnswer ? 1 : 0), questions.count - 1) }
  public var question: Question { questions[index] }
  public var card: Card { question.cards[shown - 1] }
  public var complete: Bool { answers.count == questions.count && !showingAnswer }
  public var ready: Bool {
    !showingAnswer && !complete && (mode != .sequence || shown == question.cards.count)
  }
  public var answer: Int? { showingAnswer ? answers.last : nil }
  public var correct: Bool { answer == question.total }
  public var misses: [Question] {
    zip(questions, answers).compactMap { $0.total == $1 ? nil : $0 }
  }
  public var score: Int { answers.count - misses.count }
  public var streak: Int {
    zip(questions, answers).reversed().prefix(while: { $0.total == $1 }).count
  }

  init(mode: Mode, questions: [Question], review: Bool = false) {
    self.id = UUID()
    self.mode = mode
    self.questions = questions
    self.isReview = review
  }

  // Show every value group in the first three questions, including a face card.
  static var introduction: Self {
    let first: [Card] = [
      .init(.five, .heart), .init(.king, .spade), .init(.eight, .diamond), .init(.three, .club),
      .init(.ace, .spade), .init(.nine, .club), .init(.six, .diamond), .init(.ten, .heart),
      .init(.two, .spade), .init(.queen, .heart),
    ]
    var generator = SystemRandomNumberGenerator()
    return Self(mode: .single, questions: first.map { Question(cards: [$0], using: &generator) })
  }

  static func deal(
    _ mode: Mode, settings: Settings, introduction: Bool = false,
    using generator: inout some RandomNumberGenerator
  ) -> Self {
    let count =
      switch mode {
      case .single: 1
      case .pair: 2
      case .sequence: settings.sequenceSize.rawValue
      }
    var deck = [Card]()
    // The introductory pair demonstrates cancellation. The first sequence uses all three groups.
    if introduction && mode != .single {
      let opening: [Card] =
        mode == .pair
        ? [Card(.queen, .heart), Card(.four, .spade)]
        : [
          Card(.six, .diamond), Card(.ace, .spade), Card(.nine, .heart), Card(.two, .club),
          Card(.five, .heart), Card(.eight, .diamond), Card(.king, .club), Card(.three, .heart),
          Card(.jack, .diamond), Card(.ten, .spade),
        ]
      let first = Array(opening.prefix(count))
      deck = Card.deck.filter { !first.contains($0) }.shuffled(using: &generator) + first
    }
    let questions = (0..<settings.setSize.rawValue).map { _ in
      if deck.count < count { deck = Card.deck.shuffled(using: &generator) }
      defer { deck.removeLast(count) }
      return Question(cards: Array(deck.suffix(count)), using: &generator)
    }
    return Self(mode: mode, questions: questions)
  }

  mutating func reveal() {
    guard mode == .sequence, !complete, !showingAnswer, shown < question.cards.count else { return }
    shown += 1
  }

  mutating func replay() {
    guard mode == .sequence, !complete, !showingAnswer else { return }
    shown = 1
  }

  mutating func submit(_ choice: Int) {
    guard ready, question.choices.contains(choice) else { return }
    answers.append(choice)
    showingAnswer = true
  }

  mutating func next() {
    guard showingAnswer else { return }
    showingAnswer = false
    shown = 1
  }

  var valid: Bool {
    guard (1...30).contains(questions.count), questions.allSatisfy({ $0.valid(for: mode) }),
      answers.count <= questions.count, !showingAnswer || !answers.isEmpty,
      zip(questions, answers).allSatisfy({ $0.choices.contains($1) })
    else { return false }
    if mode != .sequence || complete { return shown == 1 }
    return (1...question.cards.count).contains(shown)
      && (!showingAnswer || shown == question.cards.count)
  }
}
