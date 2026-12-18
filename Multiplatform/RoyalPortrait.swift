import CountingCore
import SwiftUI

/// A reversible miniature illustration. All paths use the same 52 × 112 card window.
struct RoyalPortrait: View {
  let court: Rank
  let suit: Suit

  var body: some View {
    Canvas { context, _ in
      let gold = Color(rgb: 0xF7C56A)
      let paper = Color(rgb: 0xFFEDD2)
      let navy = Color(rgb: 0x162F38)
      let red = Color(rgb: 0xD73454)
      let violet = Color(rgb: 0x25877F)
      let mantle = (suit == .heart || suit == .diamond) ? red : violet
      let frame = CGRect(x: 0, y: 0, width: 52, height: 112)
      context.fill(Path(frame), with: .color(navy))
      for _ in 0..<2 {
        func polygon(_ points: [(CGFloat, CGFloat)], _ color: Color) {
          var path = Path()
          path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
          path.closeSubpath()
          context.fill(path, with: .color(color))
        }

        polygon([(1, 1), (51, 1), (51, 48), (1, 30)], gold)
        polygon([(1, 2), (50, 2), (1, 51)], paper)
        polygon([(7, 43), (13, 14), (38, 14), (46, 43)], navy)
        polygon([(17, 18), (35, 17), (35, 29), (26, 38), (17, 29)], paper)
        polygon([(17, 17), (36, 16), (33, 23), (26, 20), (15, 25)], navy)
        polygon([(25, 21), (28, 28), (24, 28)], gold)
        for x: CGFloat in [19, 30] {
          context.fill(Path(CGRect(x: x, y: 24, width: 3, height: 1.7)), with: .color(navy))
        }
        polygon([(2, 42), (17, 34), (26, 41), (36, 34), (50, 42), (50, 56), (2, 56)], mantle)
        polygon([(5, 41), (10, 38), (37, 56), (30, 56)], gold)
        polygon([(47, 41), (42, 38), (15, 56), (22, 56)], gold)
        switch court {
        case .king:
          polygon([(14, 29), (26, 32), (38, 29), (33, 38), (26, 43), (19, 38)], navy)
          polygon([(11, 7), (21, 12), (26, 3), (31, 12), (41, 7), (38, 18), (14, 18)], navy)
          polygon([(14, 10), (22, 14), (26, 6), (30, 14), (38, 10), (36, 17), (16, 17)], gold)
        case .queen:
          polygon([(12, 13), (26, 3), (40, 13), (36, 19), (26, 15), (16, 19)], mantle)
          polygon([(12, 13), (26, 7), (40, 13), (26, 17)], gold)
          polygon([(22, 30), (30, 30), (26, 32)], red)
          for x: CGFloat in [11, 36] {
            context.fill(
              Path(ellipseIn: CGRect(x: x, y: 29, width: 5, height: 5)), with: .color(gold))
          }
        case .jack:
          polygon([(9, 16), (18, 6), (40, 11), (36, 18), (11, 18)], mantle)
          polygon([(30, 15), (36, 4), (46, 3), (40, 10)], navy)
          polygon([(10, 15), (37, 15), (39, 18), (11, 18)], gold)
          polygon([(22, 30), (30, 30), (26, 32)], navy)
        default: break
        }
        polygon([(26, 11), (29, 14), (26, 17), (23, 14)], red)
        for x: CGFloat in [5, 41] {
          context.fill(
            Gleam().path(in: CGRect(x: x, y: 45, width: 6, height: 9)), with: .color(paper))
        }
        context.translateBy(x: 52, y: 112)
        context.rotate(by: .degrees(180))
      }
      context.stroke(Path(frame.insetBy(dx: 2.5, dy: 2.5)), with: .color(navy), lineWidth: 0.8)
    }
    .frame(width: 52, height: 112)
    .overlay {
      Image(systemName: suit.symbol).resizable().scaledToFit().frame(width: 13, height: 13)
        .foregroundStyle(suit.paint).padding(4).background(.white, in: Circle())
        .overlay(Circle().stroke(suit.paint, lineWidth: 1))
    }
  }
}
