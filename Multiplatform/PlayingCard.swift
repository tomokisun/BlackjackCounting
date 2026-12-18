import CountingCore
import SwiftUI

extension Suit {
  var symbol: String {
    switch self {
    case .spade: "suit.spade.fill"
    case .heart: "suit.heart.fill"
    case .diamond: "suit.diamond.fill"
    case .club: "suit.club.fill"
    }
  }

  var name: String {
    switch self {
    case .heart: localized("Hearts")
    case .spade: localized("Spades")
    case .diamond: localized("Diamonds")
    case .club: localized("Clubs")
    }
  }

  var paint: Color {
    self == .heart || self == .diamond ? Color(rgb: 0xD93048) : Color(rgb: 0x142632)
  }
}

/// Draw the corners and pips on a fixed 100×140 grid so even small hands remain crisp.
struct PlayingCard: View {
  var card: Card?
  var width: CGFloat

  init(_ card: Card?, width: CGFloat) {
    self.card = card
    self.width = width
  }

  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 8)
        .fill(
          LinearGradient(
            colors: [.white, Color(rgb: 0xF9F6EE)], startPoint: .topLeading,
            endPoint: .bottomTrailing
          ))
      if let card {
        indices(card)
        indices(card).rotationEffect(.degrees(180))
        if card.rank.rawValue > 10 {
          RoyalPortrait(court: card.rank, suit: card.suit)
        } else if card.rank == .ace {
          pip(card, size: 51)
        } else {
          pips(card)
        }
      } else {
        CardBack()
      }
    }
    .frame(width: 100, height: 140)
    .compositingGroup()
    .shadow(color: .black.opacity(0.20), radius: 2, y: 1)
    .shadow(color: .black.opacity(0.28), radius: 7, y: 6)
    .scaleEffect(width / 100)
    .frame(width: width, height: width * 1.4)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(card.map { "\($0.rank.face) · \($0.suit.name)" } ?? localized("Face down"))
  }

  private func indices(_ card: Card) -> some View {
    VStack(spacing: -1) {
      Text(card.rank.face)
        .font(.system(size: card.rank.rawValue == 10 ? 17 : 20, weight: .heavy, design: .rounded))
        .tracking(card.rank.rawValue == 10 ? -1.5 : -0.6)
        .foregroundStyle(card.suit.paint)
        .frame(height: 22)
      pip(card, size: 11)
    }
    .position(x: 12, y: 20)
  }

  private func pip(_ card: Card, size: CGFloat) -> some View {
    Image(systemName: card.suit.symbol)
      .resizable().scaledToFit().foregroundStyle(card.suit.paint)
      .frame(width: size, height: size)
  }

  private func pips(_ card: Card) -> some View {
    let points = Self.positions(card.rank.rawValue)
    return ForEach(points.indices, id: \.self) { index in
      let point = points[index]
      pip(card, size: card.rank.rawValue >= 8 ? 16 : 18)
        .rotationEffect(.degrees(point.y > 70 ? 180 : 0))
        .position(point)
    }
  }

  private static func positions(_ count: Int) -> [CGPoint] {
    func row(_ y: CGFloat) -> [CGPoint] { [CGPoint(x: 33, y: y), CGPoint(x: 67, y: y)] }
    func center(_ y: CGFloat) -> CGPoint { CGPoint(x: 50, y: y) }
    let four = row(24) + row(116)
    let six = four + row(70)
    let eight = four + row(55) + row(85)
    switch count {
    case 2: return [center(24), center(116)]
    case 3: return [center(24), center(70), center(116)]
    case 4: return four
    case 5: return four + [center(70)]
    case 6: return six
    case 7: return six + [center(47)]
    case 8: return six + [center(47), center(93)]
    case 9: return eight + [center(70)]
    case 10: return eight + [center(39), center(101)]
    default: return []
    }
  }
}

private struct CardBack: View {
  private let green = Color(rgb: 0x0A504D)

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [Color(rgb: 0x238D78), green, Color(rgb: 0x199477)],
        startPoint: .topLeading, endPoint: .bottomTrailing
      )
      Canvas { context, size in
        var lines = Path()
        for x in stride(from: -140, to: 240, by: 10) {
          for direction in [-1, 1] {
            lines.move(to: CGPoint(x: x, y: 0))
            lines.addLine(to: CGPoint(x: x + direction * 140, y: 140))
          }
        }
        context.stroke(lines, with: .color(.white.opacity(0.33)), lineWidth: 0.65)
        for x in stride(from: 0, through: 94, by: 10) {
          for y in stride(from: 0, through: 134, by: 10) {
            let rect = CGRect(x: x - 2, y: y - 2, width: 4, height: 4)
            context.fill(Gleam().path(in: rect), with: .color(.white.opacity(0.72)))
          }
        }
      }
      RoundedRectangle(cornerRadius: 6).stroke(.white.opacity(0.8), lineWidth: 1.4).padding(4)
      RoundedRectangle(cornerRadius: 4).stroke(.white.opacity(0.55), lineWidth: 0.7).padding(7)
      Circle().fill(green).frame(width: 50, height: 50)
      Circle().stroke(.white.opacity(0.9), lineWidth: 1).frame(width: 48, height: 48)
      Circle().stroke(.white.opacity(0.6), lineWidth: 0.7).frame(width: 42, height: 42)
      Image(systemName: "suit.diamond.fill").font(.system(size: 24)).foregroundStyle(Ink.gold)
    }
    .clipShape(.rect(cornerRadius: 7))
    .padding(3.5)
  }
}
