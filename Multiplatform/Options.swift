import CountingCore
import SwiftUI

enum Links {
  static let support = URL(string: "https://tomokisun.github.io/BlackjackCounting/")!
  static let privacy = URL(string: "https://tomokisun.github.io/BlackjackCounting/PrivacyPolicy")!
  static let review = URL(string: "https://apps.apple.com/app/id1544949227?action=write-review")!
}

struct Options: View {
  @EnvironmentObject private var model: TrainingModel
  @Environment(\.dismiss) private var dismiss
  @State private var restart = false
  @State private var erase = false

  var body: some View {
    NavigationStack {
      Form {
        Section {
          Picker("Questions per set", selection: $model.study.settings.setSize) {
            ForEach(Settings.SetSize.allCases, id: \.self) { value in
              Text("\(value.rawValue)").tag(value)
            }
          }.pickerStyle(.segmented).accessibilityIdentifier("set-size")
          Button("Start a new set") { restart = true }
            .accessibilityIdentifier("restart")
        } header: {
          Text("Questions per set")
        } footer: {
          Text("Length changes apply to new sets. Start a new set to use them now.")
        }
        Section {
          Toggle("Show rank hints", isOn: $model.study.settings.hints)
          Toggle("Advance after a correct answer", isOn: $model.study.settings.advanceOnCorrect)
            .accessibilityIdentifier("auto")
          Toggle("Haptics", isOn: $model.study.settings.haptics)
            .accessibilityIdentifier("haptics")
        } header: {
          Text("Practice")
        }
        Section {
          Picker("Cards per question", selection: $model.study.settings.sequenceSize) {
            ForEach(Settings.SequenceSize.allCases, id: \.self) { value in
              Text("\(value.rawValue)").tag(value)
            }
          }.accessibilityIdentifier("card-count")
          Picker("Deal speed", selection: $model.study.settings.pace) {
            Text("Manual").tag(Pace.manual)
            Text("1.5 seconds").tag(Pace.steady)
            Text("0.8 seconds").tag(Pace.quick)
          }.accessibilityIdentifier("pace")
        } header: {
          Text("Sequence")
        } footer: {
          Text("Timed deals wait for you to start. VoiceOver always uses manual controls.")
        }
        Section {
          Link(destination: Links.support) { Label("Support", systemImage: "questionmark.circle") }
          Link(destination: Links.privacy) { Label("Privacy policy", systemImage: "hand.raised") }
          Link(destination: Links.review) { Label("Write a review", systemImage: "star") }
          Button("Erase practice data", role: .destructive) { erase = true }
            .accessibilityIdentifier("erase")
        } header: {
          Text("About")
        } footer: {
          Text("Practice data stays on this device. No account, ads or tracking.")
        }
      }
      .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
      .scrollContentBackground(.hidden).background(Ink.base)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }.accessibilityIdentifier("done")
        }
      }
      .alert("Replace this mode’s current set?", isPresented: $restart) {
        Button("Restart", role: .destructive) { startSet() }
        Button("Cancel", role: .cancel) {}
      } message: {
        Text("Your scores and review list will be kept.")
      }
      .alert("Erase all scores, mistakes and unfinished sets?", isPresented: $erase) {
        Button("Erase", role: .destructive) { clearProgress() }
        Button("Cancel", role: .cancel) {}
      } message: {
        Text("This cannot be undone. Your settings will be kept.")
      }
    }
    .tint(Ink.mint).preferredColorScheme(.dark)
  }

  private func startSet() {
    model.study.restart()
    dismiss()
  }

  private func clearProgress() {
    var study = Study()
    study.settings = model.study.settings
    if study.settings.setSize != .regular { study.restart() }
    model.study = study
    dismiss()
  }
}
