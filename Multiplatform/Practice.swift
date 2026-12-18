import CountingCore
import SwiftUI

struct Practice: View {
  @EnvironmentObject private var model: TrainingModel
  @Environment(\.accessibilityReduceMotion) private var reduced
  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
  @Environment(\.scenePhase) private var phase
  @Environment(\.dynamicTypeSize) private var type
  @State private var settings = false
  @State private var playing = false

  private var drill: Drill { model.study.drill }
  private var animation: Animation? {
    reduced ? nil : .spring(response: 0.32, dampingFraction: 0.85)
  }

  var body: some View {
    GeometryReader { proxy in
      let landscape = proxy.size.width > proxy.size.height * 1.25 && !type.isAccessibilitySize
      let compact = proxy.size.height < 635
      ScrollView(showsIndicators: false) {
        VStack(spacing: compact ? 10 : 16) {
          if landscape {
            HStack(spacing: 18) {
              header.frame(maxWidth: 288)
              modes
            }
          } else {
            header
            modes
          }
          if drill.complete {
            Results(drill: drill, compact: compact)
              .frame(maxWidth: 480, maxHeight: .infinity)
          } else if landscape {
            HStack(spacing: 22) {
              deal(minimum: 144)
              VStack(spacing: 14) {
                position
                controls(compact: true)
              }
              .frame(width: proxy.size.width * 0.52)
            }
          } else {
            position
            deal(minimum: compact ? 138 : 203)
            controls(compact: compact)
          }
        }
        .padding(.horizontal, compact ? 16 : 21)
        .padding(.top, compact ? 4 : 11)
        .padding(.bottom, compact ? 12 : 23)
        .frame(maxWidth: landscape ? 940 : 570, minHeight: proxy.size.height)
        .frame(maxWidth: .infinity)
      }
      .scrollBounceWhenAvailable()
    }
    .background(Felt())
    .foregroundStyle(Ink.text)
    .sheet(isPresented: $settings) { Options() }
    .onChange(of: phase) { newPhase in if newPhase != .active { playing = false } }
    .onChange(of: model.tab) { _ in playing = false }
    .onChange(of: drill.id) { _ in playing = false }
    .task(id: timer) { await advanceIfNeeded(timer) }
  }

  private var header: some View {
    HStack(spacing: 8) {
      Brand()
      Spacer(minLength: 0)
      IconButton(
        icon: model.study.settings.hints ? "lightbulb.fill" : "lightbulb",
        title: model.study.settings.hints ? "Hide hints" : "Show hints"
      ) {
        model.study.settings.hints.toggle()
      }
      .accessibilityIdentifier("hints")
      IconButton(icon: "slider.horizontal.3", title: "Settings") {
        playing = false
        settings = true
      }.accessibilityIdentifier("settings")
    }
  }

  @ViewBuilder private var modes: some View {
    if drill.isReview {
      HStack {
        Label(localized("Review") + " · " + drill.mode.title, systemImage: "arrow.counterclockwise")
          .font(.headline).foregroundStyle(Ink.gold)
        Spacer()
        Button("End review") { model.study.endReview() }
          .font(.subheadline.bold()).frame(minHeight: 44)
          .accessibilityIdentifier("end-review")
      }
    } else {
      HStack(spacing: 3) {
        ForEach(Mode.allCases, id: \.self) { mode in
          let selected = drill.mode == mode
          Button {
            withAnimation(animation) { model.study.select(mode) }
          } label: {
            HStack(spacing: 6) {
              if type < .xLarge {
                Image(systemName: mode.icon).font(.system(size: 13, weight: .semibold))
              }
              Text(mode.title).font(.system(.subheadline, design: .rounded).bold())
                .lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 3)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(selected ? Ink.base : Ink.secondary)
            .background(selected ? Ink.mint : .clear, in: Capsule())
            .contentShape(Capsule())
          }
          .buttonStyle(TapStyle())
          .accessibilityLabel(mode.title)
          .accessibilityIdentifier("mode-" + mode.rawValue)
          .accessibilityAddTraits(selected ? .isSelected : [])
        }
      }
      .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      .padding(4)
      .background(.black.opacity(0.21), in: Capsule())
      .overlay(Capsule().strokeBorder(Ink.line))
    }
  }

  private var position: some View {
    HStack(spacing: 11) {
      Text(verbatim: "\(drill.index + 1) / \(drill.questions.count)")
        .monospacedDigit()
      HStack(spacing: drill.questions.count > 10 ? 3 : 5) {
        ForEach(drill.questions.indices, id: \.self) { index in
          Capsule().fill(progressColor(index)).frame(height: 6)
        }
      }
      Label("\(drill.streak)", systemImage: "flame.fill")
        .labelStyle(FlameStyle()).monospacedDigit()
    }
    .padding(.horizontal, 4)
    .font(.system(.subheadline, design: .rounded).bold())
    .foregroundStyle(Ink.secondary)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(
      localized("Question") + " \(drill.index + 1) / \(drill.questions.count) · "
        + localized("Streak")
        + " \(drill.streak)"
    )
    .accessibilityIdentifier("position")
  }

  private func progressColor(_ index: Int) -> Color {
    if index < drill.answers.count {
      return drill.questions[index].total == drill.answers[index] ? Ink.mint : Ink.rose
    }
    return index == drill.index ? Ink.text : .white.opacity(0.16)
  }

  private func deal(minimum: CGFloat) -> some View {
    Deal(drill: drill)
      .frame(minHeight: minimum)
      .frame(maxHeight: .infinity)
      .gesture(
        DragGesture(minimumDistance: 32).onEnded { value in
          guard value.translation.width < -52,
            abs(value.translation.height) < abs(value.translation.width)
          else { return }
          if drill.showingAnswer { next() } else if !drill.ready && !playing { reveal() }
        })
  }

  @ViewBuilder private func controls(compact: Bool) -> some View {
    if drill.showingAnswer {
      Feedback(drill: drill, compact: compact, next: next)
    } else {
      VStack(spacing: compact ? 10 : 17) {
        if drill.mode == .sequence {
          HStack(spacing: 8) {
            Text(localized("Card") + " \(drill.shown) / \(drill.question.cards.count)")
              .accessibilityIdentifier("sequence-position")
              .font(.subheadline.weight(.semibold)).monospacedDigit().foregroundStyle(Ink.secondary)
            Spacer()
            Button {
              replay()
            } label: {
              Label("Replay", systemImage: "arrow.counterclockwise")
                .font(.subheadline.bold()).frame(minHeight: 44)
            }
            .accessibilityIdentifier("replay")
            .disabled(drill.shown == 1 && !playing)
          }
        }
        Text(prompt).fixedSize(horizontal: false, vertical: true).font(
          .system(.title3, design: .rounded).weight(.bold)
        ).multilineTextAlignment(.center)
        if drill.ready {
          if drill.mode != .single && model.study.settings.hints { ReferenceStrip() }
          AnswerButtons(drill: drill, compact: compact)
        } else {
          Primary(
            title: revealTitle, icon: playing ? "pause.fill" : "rectangle.stack.fill",
            action: dealTapped
          )
          .accessibilityIdentifier("reveal")
        }
      }
    }
  }

  private var prompt: String {
    switch drill.mode {
    case .single: localized("What’s the Hi-Lo value?")
    case .pair: localized("What’s the pair total?")
    case .sequence:
      drill.ready ? localized("What’s the final count?") : localized("Keep a count from zero.")
    }
  }

  private var revealTitle: String {
    if model.study.settings.pace == .manual || voiceOver { return localized("Next card") }
    if playing { return localized("Pause") }
    return drill.shown == 1 ? localized("Start dealing") : localized("Resume")
  }

  private func dealTapped() {
    if model.study.settings.pace == .manual || voiceOver { reveal() } else { playing.toggle() }
  }

  private func next() {
    playing = false
    withAnimation(animation) { model.study.next() }
  }

  private func reveal() {
    withAnimation(animation) { model.study.reveal() }
    if model.study.settings.haptics { UISelectionFeedbackGenerator().selectionChanged() }
    if drill.ready { playing = false }
  }

  private func replay() {
    playing = false
    withAnimation(animation) { model.study.replay() }
  }

  private struct TimerKey: Equatable {
    let id: UUID
    let index: Int
    let shown: Int
    let moveToNext: Bool
    let delay: Int
  }

  private var timer: TimerKey? {
    guard model.tab == .practice, phase == .active, !voiceOver, !settings, !drill.complete else {
      return nil
    }
    let advance = drill.correct && model.study.settings.advanceOnCorrect
    let pace = model.study.settings.pace.rawValue
    guard advance || (playing && !drill.ready && !drill.showingAnswer && pace > 0) else {
      return nil
    }
    return TimerKey(
      id: drill.id, index: drill.index, shown: drill.shown,
      moveToNext: advance, delay: advance ? 850 : pace)
  }

  private func advanceIfNeeded(_ token: TimerKey?) async {
    guard let token else { return }
    do { try await Task.sleep(for: .milliseconds(token.delay)) } catch { return }
    guard !Task.isCancelled, token == timer else { return }
    if token.moveToNext { next() } else { reveal() }
  }
}

private struct FlameStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: 4) {
      configuration.icon.foregroundStyle(Ink.gold)
      configuration.title.foregroundStyle(Ink.text)
    }
  }
}

extension View {
  @ViewBuilder func scrollBounceWhenAvailable() -> some View {
    if #available(iOS 16.4, *) { self.scrollBounceBehavior(.basedOnSize) } else { self }
  }
}
