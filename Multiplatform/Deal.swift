import CountingCore
import SwiftUI

struct Deal: View {
  let drill: Drill
  @Environment(\.accessibilityReduceMotion) private var reduced

  var body: some View {
    GeometryReader { proxy in
      let width = min(
        proxy.size.height / 1.79, proxy.size.width * (drill.mode == .pair ? 0.407 : 0.52), 216)
      let card = drill.card
      ZStack {
        ornaments.frame(width: width * 1.95, height: width * 1.9)
        if drill.mode == .pair {
          HStack(spacing: -width * 0.095) {
            PlayingCard(card, width: width).rotationEffect(.degrees(-8)).offset(y: -2)
            PlayingCard(drill.question.cards[1], width: width).rotationEffect(.degrees(8)).offset(
              y: 3)
          }
          .id(drill.index).transition(transition)
        } else {
          PlayingCard(nil, width: width * 0.97).accessibilityHidden(true).rotationEffect(
            .degrees(-13)
          ).offset(x: -width * 0.15, y: 1)
          PlayingCard(card, width: width)
            .rotationEffect(.degrees(5)).offset(x: width * 0.085)
            .id("\(drill.id)-\(drill.index)-\(drill.shown)")
            .transition(transition)
        }
      }
      .frame(width: proxy.size.width, height: proxy.size.height)
      .contentShape(Rectangle())
      .accessibilityElement(children: .combine)
      .accessibilityIdentifier("cards")
    }
  }

  private var transition: AnyTransition {
    if reduced { return .opacity }
    return .asymmetric(
      insertion: .offset(x: 92, y: -55).combined(with: .scale(scale: 0.85)).combined(
        with: .opacity),
      removal: .offset(x: -88, y: 18).combined(with: .opacity))
  }

  private var ornaments: some View {
    ZStack {
      Circle().stroke(Ink.mint.opacity(0.12), lineWidth: 1)
      Circle().inset(by: 8).stroke(
        Ink.mint.opacity(0.16), style: StrokeStyle(lineWidth: 1, dash: [2, 6]))
      Circle().inset(by: 23).fill(Ink.mint.opacity(0.035))
      ForEach(0..<4, id: \.self) { i in
        Gleam().fill(i.isMultiple(of: 2) ? Ink.gold : Ink.mint)
          .frame(width: i.isMultiple(of: 2) ? 12 : 8, height: i.isMultiple(of: 2) ? 16 : 11)
          .frame(maxHeight: .infinity, alignment: .top)
          .rotationEffect(.degrees([49, 121, 232, 295][i]))
      }
    }.accessibilityHidden(true)
  }
}
