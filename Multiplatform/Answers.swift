import CountingCore
import SwiftUI

func ranks(for number: Int) -> String {
  switch number {
  case -1: "10 J Q K A"
  case 0: "7 8 9"
  default: "2 3 4 5 6"
  }
}

struct ReferenceStrip: View {
  var body: some View {
    HStack(spacing: 12) {
      ForEach([-1, 0, 1], id: \.self) { value in
        VStack(spacing: 3) {
          Text(verbatim: signed(value)).font(.system(.headline, design: .rounded).bold())
            .foregroundStyle(Ink.color(value))
          Text(verbatim: ranks(for: value)).foregroundStyle(Ink.secondary)
            .font(.system(.footnote, design: .rounded).weight(.semibold))
        }
        .lineLimit(1).minimumScaleFactor(0.65).frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
      }
    }.accessibilityIdentifier("reference")
  }
}

struct AnswerButtons: View {
  @EnvironmentObject private var model: TrainingModel
  let drill: Drill
  let compact: Bool

  var body: some View {
    HStack(spacing: drill.mode == .pair ? 7 : 10) {
      ForEach(drill.question.choices, id: \.self) { value in
        let color = Ink.color(value)
        let hints = drill.mode == .single && model.study.settings.hints
        Button {
          model.answer(value)
        } label: {
          VStack(spacing: 3) {
            Text(verbatim: signed(value))
              .font(.system(size: drill.mode == .pair ? 29 : 36, weight: .heavy, design: .rounded))
              .monospacedDigit().tracking(-1)
            if hints {
              Text(verbatim: ranks(for: value)).font(
                .system(size: 14, weight: .bold, design: .rounded))
            }
          }
          .foregroundStyle(Ink.base)
          .lineLimit(1).minimumScaleFactor(0.64)
          .padding(.horizontal, 4)
          .frame(maxWidth: .infinity, minHeight: hints ? (compact ? 76 : 93) : (compact ? 60 : 75))
          .background(
            LinearGradient(
              colors: [color, color.opacity(0.89)], startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
          )
          .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(.white.opacity(0.3))
          )
          .shadow(color: color.opacity(0.15), radius: 10, y: 4)
        }
        .buttonStyle(TapStyle())
        .accessibilityLabel(signed(value) + (hints ? ", " + ranks(for: value) : ""))
        .accessibilityIdentifier("answer-\(value)")
      }
    }
  }
}

struct Feedback: View {
  let drill: Drill
  let compact: Bool
  let next: () -> Void

  private var tint: Color { drill.correct ? Ink.mint : Ink.rose }

  var body: some View {
    VStack(spacing: compact ? 9 : 14) {
      VStack(spacing: 8) {
        HStack(spacing: 8) {
          Image(systemName: drill.correct ? "checkmark.circle.fill" : "xmark.circle.fill")
            .foregroundStyle(tint).accessibilityHidden(true)
          Text(drill.correct ? localized("Correct") : localized("Answer"))
          Text(verbatim: signed(drill.question.total)).foregroundStyle(
            Ink.color(drill.question.total))
        }
        .font(.system(.title2, design: .rounded).bold())
        if drill.mode == .single {
          Text(reason).multilineTextAlignment(.center).foregroundStyle(Ink.secondary)
            .font(.system(.body, design: .rounded).weight(.medium))
        } else {
          Breakdown(question: drill.question)
        }
        if let answer = drill.answer, !drill.correct {
          Text(
            localized("Your answer") + "  " + signed(answer) + "   ·   "
              + localized("Added to review")
          )
          .font(.subheadline.weight(.semibold)).foregroundStyle(Ink.rose)
          .multilineTextAlignment(.center)
        }
      }
      .accessibilityElement(children: .combine)
      .accessibilityIdentifier("feedback")
      Primary(
        title: isLast ? localized("See results") : localized("Next question"),
        icon: isLast ? "checkmark" : "arrow.right", action: next
      )
      .accessibilityIdentifier("next")
    }
  }

  private var reason: String {
    switch drill.question.total {
    case -1: localized("Subtract 1 for 10, J, Q, K or A.")
    case 0: localized("7, 8 and 9 leave the count unchanged.")
    default: localized("Add 1 for any card from 2 to 6.")
    }
  }
  private var isLast: Bool { drill.answers.count == drill.questions.count }
}

struct Breakdown: View {
  let question: Question
  private var cards: [Card] { question.cards }
  var body: some View {
    VStack(spacing: 5) {
      ForEach(0..<((cards.count + 4) / 5), id: \.self) { row in
        HStack(spacing: 8) {
          ForEach((row * 5)..<min(row * 5 + 5, cards.count), id: \.self) { index in
            let card = cards[index]
            VStack(spacing: 4) {
              HStack(spacing: 3) {
                Text(verbatim: card.rank.face)
                Image(systemName: card.suit.symbol).font(.caption)
                  .foregroundStyle(
                    card.suit == .heart || card.suit == .diamond ? Ink.rose : Ink.text)
              }
              Text(verbatim: signed(card.rank.value)).foregroundStyle(Ink.color(card.rank.value))
            }
            .font(.system(.subheadline, design: .rounded).bold()).lineLimit(1).minimumScaleFactor(
              0.65
            )
            .frame(maxWidth: 60).padding(.vertical, 6)
            .background(.black.opacity(0.17), in: RoundedRectangle(cornerRadius: 11))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(card.rank.face + ", " + signed(card.rank.value))
          }
        }
        if cards.count > 2 {
          let totals = question.runningTotals.dropFirst(row * 5).prefix(5)
          HStack(spacing: 7) {
            Text("Running total").foregroundStyle(Ink.secondary)
            Text(verbatim: totals.map(signed).joined(separator: " → ")).foregroundStyle(Ink.text)
          }
          .font(.system(.footnote, design: .rounded).weight(.semibold))
          .monospacedDigit().lineLimit(1).minimumScaleFactor(0.67)
        }
      }
    }
  }
}

struct Results: View {
  @EnvironmentObject private var model: TrainingModel
  let drill: Drill
  let compact: Bool
  @State private var expanded = false

  private var diameter: CGFloat { compact ? 112 : 165 }

  var body: some View {
    VStack(spacing: compact ? 10 : 21) {
      Spacer(minLength: 0)
      ZStack {
        Circle().stroke(.white.opacity(0.11), lineWidth: 10)
        Circle().trim(from: 0, to: Double(drill.score) / Double(drill.questions.count))
          .stroke(Ink.mint.gradient, style: StrokeStyle(lineWidth: 10, lineCap: .round))
          .rotationEffect(.degrees(-90))
        VStack(spacing: 2) {
          Image(systemName: drill.misses.isEmpty ? "trophy.fill" : "flag.checkered")
            .foregroundStyle(Ink.gold)
          Text(verbatim: "\(drill.score)/\(drill.questions.count)")
            .font(.system(size: compact ? 29 : 39, weight: .heavy, design: .rounded))
            .minimumScaleFactor(0.65).lineLimit(1)
          Text("Correct").foregroundStyle(Ink.secondary).font(.subheadline.bold())
        }.padding(compact ? 10 : 16)
      }
      .frame(width: diameter, height: diameter).accessibilityElement(children: .combine)
      Text(drill.misses.isEmpty ? localized("Perfect set!") : localized("Set complete"))
        .font(.system(compact ? .title2 : .title, design: .rounded).bold()).accessibilityIdentifier(
          "summary")
      if !drill.misses.isEmpty {
        let misses = drill.answers.indices.filter { drill.answers[$0] != drill.questions[$0].total }
        VStack(spacing: compact ? 6 : 12) {
          HStack {
            Text("Review these cards").captionLabel()
            Spacer()
            if misses.count > (compact ? 1 : 3) {
              Button(expanded ? localized("Show less") : localized("Show all")) {
                expanded.toggle()
              }
              .font(.subheadline.bold()).frame(minHeight: 44).accessibilityIdentifier("expand")
            }
          }
          ForEach(Array(misses.prefix(expanded ? misses.count : (compact ? 1 : 3))), id: \.self) {
            index in
            let question = drill.questions[index]
            HStack {
              Text(verbatim: question.cards.map(\.rank.face).joined(separator: "  "))
                .font(.system(.headline, design: .rounded))
                .lineLimit(2).minimumScaleFactor(0.75)
              Spacer()
              Text(verbatim: signed(drill.answers[index])).foregroundStyle(Ink.secondary)
              Image(systemName: "arrow.right").font(.caption).foregroundStyle(Ink.secondary)
              Text(verbatim: signed(question.total)).foregroundStyle(Ink.color(question.total))
                .bold()
            }.accessibilityElement(children: .combine)
          }
        }.panel(padding: compact ? 10 : 18)
      }
      Spacer(minLength: 0)
      if !drill.misses.isEmpty {
        Primary(
          title: localized("Retry mistakes") + " (\(drill.misses.count))",
          icon: "arrow.counterclockwise"
        ) {
          model.study.beginReview(drill.mode, thisSetOnly: true)
        }.accessibilityIdentifier("retry")
      }
      if drill.isReview {
        Primary(title: localized("Back to practice"), icon: "arrow.right", color: Ink.ice) {
          model.study.endReview()
        }.accessibilityIdentifier("return")
      } else {
        Primary(
          title: localized("New set"), icon: "shuffle",
          color: drill.misses.isEmpty ? Ink.mint : Ink.ice
        ) {
          model.study.restart()
        }.accessibilityIdentifier("new-set")
      }
    }
  }
}
