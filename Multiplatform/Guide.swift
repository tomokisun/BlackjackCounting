import CountingCore
import SwiftUI

struct Guide: View {
  @EnvironmentObject private var model: TrainingModel
  @State private var step = 2
  private let example = [Card(.four, .heart), Card(.eight, .club), Card(.king, .spade)]

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        Text("Hi-Lo guide").font(.system(.largeTitle, design: .rounded).bold())
          .accessibilityAddTraits(.isHeader)
        Text(
          "Start at zero. Each card adds one, changes nothing or subtracts one. The suit doesn’t matter."
        )
        .font(.body).foregroundStyle(Ink.secondary).fixedSize(horizontal: false, vertical: true)
        VStack(spacing: 0) {
          rule(1, "Add one", .five, .heart)
          Divider().padding(.vertical, 14)
          rule(0, "No change", .eight, .club)
          Divider().padding(.vertical, 14)
          rule(-1, "Subtract one", .king, .diamond)
        }.panel()
        Text("Try a short sequence").font(.system(.title2, design: .rounded).bold())
        VStack(spacing: 17) {
          Text("Tap a card to see the count up to that point.")
            .font(.subheadline).foregroundStyle(Ink.secondary).frame(
              maxWidth: .infinity, alignment: .leading)
          HStack(spacing: 8) {
            ForEach(example.indices, id: \.self) { index in
              let card = example[index]
              Button {
                step = index
              } label: {
                VStack(spacing: 10) {
                  PlayingCard(card, width: 62)
                  Text(verbatim: signed(card.rank.value)).font(.headline.bold()).foregroundStyle(
                    Ink.color(card.rank.value))
                }
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .opacity(step < index ? 0.42 : 1)
                .background(
                  step == index ? Ink.mint.opacity(0.1) : .clear,
                  in: RoundedRectangle(cornerRadius: 16)
                )
                .overlay(
                  RoundedRectangle(cornerRadius: 16).strokeBorder(step == index ? Ink.mint : .clear)
                )
              }
              .buttonStyle(TapStyle()).accessibilityIdentifier("example-\(index)")
              .accessibilityAddTraits(step == index ? .isSelected : [])
            }
          }
          Text(equation).font(.system(.title3, design: .rounded).bold()).monospacedDigit()
            .foregroundStyle(Ink.mint).accessibilityIdentifier("equation")
        }.panel()
        DisclosureGroup {
          VStack(alignment: .leading, spacing: 12) {
            ForEach(Mode.allCases, id: \.self) { mode in
              Button {
                model.select(mode)
              } label: {
                HStack(spacing: 15) {
                  Image(systemName: mode.icon).frame(width: 22).foregroundStyle(Ink.mint)
                  VStack(alignment: .leading, spacing: 5) {
                    Text(mode.title).font(.headline)
                    Text(detail(mode)).font(.subheadline).foregroundStyle(Ink.secondary)
                      .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                  }
                  Spacer()
                  Image(systemName: "chevron.right").foregroundStyle(Ink.secondary).font(
                    .caption.bold())
                }.panel(padding: 16)
              }.buttonStyle(TapStyle()).accessibilityIdentifier("guide-\(mode.rawValue)")
            }
            Text("Practice only. All cards are dealt by the app. No live tracking, bets or prizes.")
              .font(.footnote).foregroundStyle(Ink.secondary).padding(.top, 6)
          }.padding(.top, 8)
        } label: {
          Text("Choose a drill").font(.system(.headline, design: .rounded).bold()).frame(
            minHeight: 44)
        }.tint(Ink.mint)
      }.padding(20).frame(maxWidth: 620)
    }.frame(maxWidth: .infinity).foregroundStyle(Ink.text).background(Ink.base.ignoresSafeArea())
  }

  private func rule(_ value: Int, _ title: LocalizedStringKey, _ rank: Rank, _ suit: Suit)
    -> some View
  {
    HStack(spacing: 18) {
      PlayingCard(Card(rank, suit), width: 44).accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 5) {
        Text(title).font(.subheadline.bold()).foregroundStyle(Ink.secondary)
        Text(verbatim: ranks(for: value))
          .font(.system(.title3, design: .rounded).bold()).monospacedDigit()
      }
      Spacer(minLength: 0)
      Text(verbatim: signed(value)).font(.system(size: 29, weight: .heavy, design: .rounded))
        .foregroundStyle(Ink.color(value))
    }.accessibilityElement(children: .combine)
  }

  private var equation: String {
    let cards = example.prefix(step + 1)
    let sum = cards.reduce(0) { $0 + $1.rank.value }
    return "0 "
      + cards.map { $0.rank.value < 0 ? "− 1" : "+ \($0.rank.value)" }.joined(separator: " ")
      + " = " + signed(sum)
  }

  private func detail(_ mode: Mode) -> String {
    switch mode {
    case .single: localized("Choose the value of one card. Tap the bulb to hide the hints.")
    case .pair: localized("Add two values. A low card and a high card cancel out.")
    case .sequence: localized("Remember the total as the cards change. Answer after the last card.")
    }
  }
}
