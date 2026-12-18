public enum Suit: String, Codable, CaseIterable, Sendable {
  case heart, club, diamond, spade
}

public enum Rank: Int, Codable, CaseIterable, Sendable {
  case ace = 1
  case two, three, four, five, six, seven, eight, nine, ten, jack, queen, king

  public var face: String {
    switch self {
    case .ace: "A"
    case .jack: "J"
    case .queen: "Q"
    case .king: "K"
    default: String(rawValue)
    }
  }

  public var value: Int {
    switch self {
    case .two, .three, .four, .five, .six: 1
    case .seven, .eight, .nine: 0
    case .ten, .jack, .queen, .king, .ace: -1
    }
  }
}

public struct Card: Hashable, Codable, Sendable {
  public let rank: Rank
  public let suit: Suit

  public init(_ rank: Rank, _ suit: Suit) {
    self.rank = rank
    self.suit = suit
  }

  static let deck = Suit.allCases.flatMap { suit in Rank.allCases.map { Card($0, suit) } }
}

public enum Mode: String, Codable, CaseIterable, Sendable {
  case single, pair, sequence
}

public enum Pace: Int, CaseIterable, Codable, Sendable {
  case manual = 0
  case steady = 1500
  case quick = 800
}

public struct Settings: Equatable, Codable, Sendable {
  public enum SetSize: Int, CaseIterable, Codable, Sendable {
    case short = 5
    case regular = 10
    case long = 20
  }
  public enum SequenceSize: Int, CaseIterable, Codable, Sendable {
    case five = 5
    case ten = 10
  }
  public var setSize: SetSize = .regular
  public var sequenceSize: SequenceSize = .five
  public var pace: Pace = .manual
  public var hints = true
  public var advanceOnCorrect = false
  public var haptics = true

  public init() {}
}

/// A question contains only cards dealt by the app. User input is limited to fixed answers.
public struct Question: Equatable, Codable, Sendable {
  public let cards: [Card]
  public let choices: [Int]
  public var total: Int { cards.reduce(0) { $0 + $1.rank.value } }

  public var runningTotals: [Int] {
    var total = 0
    return cards.map { card in
      total += card.rank.value
      return total
    }
  }

  init(cards: [Card], using generator: inout some RandomNumberGenerator) {
    self.cards = cards
    switch cards.count {
    case 1: choices = [-1, 0, 1]
    case 2: choices = [-2, -1, 0, 1, 2]
    default:
      let sum = cards.reduce(0) { $0 + $1.rank.value }
      let lower = max(-cards.count, sum - 2)
      let upper = min(sum, cards.count - 2)
      let first = Int.random(in: lower...upper, using: &generator)
      choices = Array(first...(first + 2))
    }
  }

  func valid(for mode: Mode) -> Bool {
    guard Set(cards).count == cards.count, choices.contains(total) else { return false }
    switch mode {
    case .single: return cards.count == 1 && choices == [-1, 0, 1]
    case .pair: return cards.count == 2 && choices == [-2, -1, 0, 1, 2]
    case .sequence:
      return Settings.SequenceSize(rawValue: cards.count) != nil && choices.count == 3
        && Set(choices).count == 3
        && choices.allSatisfy { (-cards.count...cards.count).contains($0) }
    }
  }
}
