import CountingCore
import SwiftUI

struct Progress: View {
  @EnvironmentObject private var model: TrainingModel
  private var study: Study { model.study }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("Progress").font(.system(.largeTitle, design: .rounded).bold()).accessibilityAddTraits(
          .isHeader)
        HStack(alignment: .top, spacing: 6) {
          metric("Accuracy", study.total.attempts == 0 ? "–" : "\(study.total.percent)%", Ink.mint)
          metric("Answered", String(study.total.attempts), Ink.text)
          metric("Best streak", String(study.best), Ink.gold)
        }.panel(padding: 16)
        if study.total.attempts == 0 {
          VStack(spacing: 17) {
            Image(systemName: "chart.bar.fill").font(.largeTitle).foregroundStyle(Ink.mint)
            Text(
              "Answer your first question to start your chart. Missed cards will appear here for review."
            )
            .foregroundStyle(Ink.secondary).multilineTextAlignment(.center)
            Primary(title: localized("Start practice"), icon: "arrow.right") {
              model.select(.single)
            }
          }.panel()
        } else {
          TimelineView(.periodic(from: .now, by: 60)) { context in
            bars(study.week(ending: context.date))
          }
          Text("Practice by mode").font(.system(.title2, design: .rounded).bold())
          ForEach(Mode.allCases, id: \.self) { mode in
            modeRow(mode)
          }
          Text(
            "Each try counts, including reviews. Answer correctly to clear the same ranks from your review list. Up to 30 mistakes are saved per mode."
          )
          .font(.footnote).foregroundStyle(Ink.secondary)
        }
      }
      .padding(20).frame(maxWidth: 620)
    }.frame(maxWidth: .infinity).foregroundStyle(Ink.text).background(Ink.base.ignoresSafeArea())
  }

  private func metric(_ title: LocalizedStringKey, _ number: String, _ color: Color) -> some View {
    VStack(spacing: 6) {
      Text(number).font(.system(.title, design: .rounded).weight(.heavy)).foregroundStyle(color)
        .lineLimit(1).minimumScaleFactor(0.5)
      Text(title).font(.subheadline.weight(.medium)).foregroundStyle(Ink.secondary)
    }.frame(maxWidth: .infinity).multilineTextAlignment(.center).accessibilityElement(
      children: .combine)
  }

  private func bars(_ days: [PracticeDay]) -> some View {
    let maximum = max(days.map(\.score.attempts).max() ?? 0, 1)
    return VStack(alignment: .leading, spacing: 18) {
      Text("Questions · Last 7 days").font(.headline)
      HStack(alignment: .bottom, spacing: 5) {
        ForEach(days, id: \.date) { day in
          let today = Calendar.current.isDateInToday(day.date)
          let count = day.score.attempts
          VStack(spacing: 6) {
            Text(verbatim: "\(count)").font(.caption.bold()).monospacedDigit()
            Capsule().fill(today ? Ink.mint : (count == 0 ? Ink.line : Ink.ice))
              .frame(width: 16, height: max(4, 70 * CGFloat(count) / CGFloat(maximum)))
            Text(day.date, format: .dateTime.weekday(.abbreviated)).font(.caption.weight(.medium))
              .foregroundStyle(today ? Ink.mint : Ink.secondary)
          }
          .lineLimit(1).minimumScaleFactor(0.65).frame(maxWidth: .infinity)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(day.date.formatted(date: .abbreviated, time: .omitted) + ", \(count)")
        }
      }
    }.panel()
  }

  private func modeRow(_ mode: Mode) -> some View {
    let score = study.score(for: mode)
    let count = study.pending(mode)
    return Button {
      if count == 0 { model.select(mode) } else { model.review(mode) }
    } label: {
      VStack(spacing: 12) {
        HStack(spacing: 10) {
          Label(mode.title, systemImage: mode.icon).font(.headline)
          if score.attempts > 0 {
            Text(verbatim: "\(score.hits)/\(score.attempts)").font(.subheadline).monospacedDigit()
              .foregroundStyle(Ink.secondary)
          }
          Spacer(minLength: 1)
          HStack(spacing: 6) {
            Text(count == 0 ? localized("Practice") : localized("Review") + " (\(count))")
            Image(systemName: count == 0 ? "arrow.right" : "arrow.counterclockwise")
          }
          .font(.subheadline.bold()).foregroundStyle(count == 0 ? Ink.mint : Ink.gold)
        }
        if score.attempts > 0 {
          ProgressView(value: Double(score.hits), total: Double(score.attempts))
            .tint(Ink.mint).accessibilityLabel("Accuracy")
        }
      }
      .fixedSize(horizontal: false, vertical: true)
      .frame(minHeight: 44)
      .panel(padding: 16)
    }
    .buttonStyle(TapStyle()).accessibilityIdentifier("progress-\(mode.rawValue)")
  }
}
