import SwiftUI

/// A pane for fine-tuning and testing: motion, timing, scoring, result previews and jumping to questions.
/// Opened from the home screen's settings button, or by shaking the device.
struct SettingsView: View {
  var onPreview: (Constitution) -> Void
  /// Opens the evaluation at a given question index.
  var onJump: (Int) -> Void = { _ in }

  @Environment(TuningSettings.self) private var settings
  @Environment(EvaluationStore.self) private var store
  @Environment(ReflectionStore.self) private var reflections
  @Environment(DailyQuestions.self) private var daily
  @Environment(\.dismiss) private var dismiss
  @AppStorage("welcome.seen") private var hasSeenWelcome = false
  @State private var isConfirmingRemoval = false
  @State private var isConfirmingQuestions = false

  var body: some View {
    @Bindable var settings = settings
    NavigationStack {
      Form {
        Section {
          Picker("Time of day", selection: $settings.phaseOverride) {
            Text("Follow the clock").tag(-1)
            ForEach(DayPhase.allCases) { Text($0.lightName).tag($0.rawValue) }
          }
          Picker("Season", selection: $settings.seasonOverride) {
            Text("Follow the calendar").tag(-1)
            ForEach(Season.allCases) { Text($0.name).tag($0.rawValue) }
          }
          Button("Forget my dosha", role: .destructive) { reflections.forgetConstitution() }
            .disabled(reflections.constitution == nil)
          Button("Clear today's questions", role: .destructive) { isConfirmingQuestions = true }
            .disabled(store.answers.isEmpty && daily.answeredToday == 0 && !daily.isSkippedToday)
            .confirmationDialog("Clear every answer to Today's question?", isPresented: $isConfirmingQuestions, titleVisibility: .visible) {
              Button("Clear today's questions", role: .destructive) {
                store.clear()
                daily.reset()
              }
            } message: {
              Text("The questions start again from the first; your dosha, if you have one, stays.")
            }
          Button("Show the welcome again") {
            hasSeenWelcome = false
            dismiss()
          }
        } header: {
          Text("Today")
        } footer: {
          Text("Preview any time of day or season. Previewing a result below also sets it as your dosha; forget it to see Today before the evaluation.")
        }

        Section {
          Button("Fill with sample reflections") { reflections.fillWithSampleReflections() }
          Button("Remove all reflections", role: .destructive) { isConfirmingRemoval = true }
            .disabled(reflections.entries.isEmpty && reflections.notes.isEmpty)
            .confirmationDialog("Remove every check-in and reflection?", isPresented: $isConfirmingRemoval, titleVisibility: .visible) {
              Button("Remove all reflections", role: .destructive) { reflections.removeAllReflections() }
            }
        } header: {
          Text("Reflections")
        } footer: {
          Text("Sample reflections replace what's there with a year of check-ins and reflections through every part of the day, up to now, so patterns have something to notice.")
        }

        Section {
          Button("Vata") { preview([.vata: 9, .pitta: 3, .kapha: 2]) }
          Button("Pitta") { preview([.vata: 3, .pitta: 9, .kapha: 2]) }
          Button("Kapha") { preview([.vata: 2, .pitta: 3, .kapha: 9]) }
          Button("Vata–Pitta") { preview([.vata: 6, .pitta: 6, .kapha: 2]) }
          Button("Pitta–Kapha") { preview([.vata: 2, .pitta: 6, .kapha: 6]) }
          Button("Vata–Kapha") { preview([.vata: 6, .pitta: 2, .kapha: 6]) }
          Button("Tridoshic") { preview([.vata: 5, .pitta: 5, .kapha: 4]) }
        } header: {
          Text("Preview a Result")
        }

        Section {
          ForEach(Array(QuizQuestion.evaluation.enumerated()), id: \.offset) { index, question in
            Button {
              dismiss()
              onJump(index)
            } label: {
              HStack {
                Text("\(index + 1)")
                  .monospacedDigit()
                  .foregroundStyle(Palette.softInk)
                  .frame(width: 28, alignment: .leading)
                Text(question.category)
              }
            }
          }
        } header: {
          Text("Jump to a Question")
        }

        Section {
          slider("Breath depth", value: $settings.breathDepth, in: 0...2, format: .percent.precision(.fractionLength(0)))
          slider("Breath length", value: $settings.breathDuration, in: 2...12, unit: "s")
        } header: {
          Text("Dosha Orbs")
        }

        Section {
          slider("Float before gathering", value: $settings.elementsHold, in: 0.5...10, unit: "s")
          slider("Gathering time", value: $settings.elementsGather, in: 0.5...6, unit: "s")
          slider("Loop length", value: $settings.loopLength, in: 4...20, unit: "s")
        } header: {
          Text("Five Elements")
        }

        Section {
          Toggle("Answer motion", isOn: $settings.answerMotion)
          slider("Motion speed", value: $settings.motionSpeed, in: 0.25...2, format: .percent.precision(.fractionLength(0)))
            .disabled(!settings.answerMotion)
          Toggle("Haptics", isOn: $settings.haptics)
        } header: {
          Text("Evaluation")
        } footer: {
          Text("Answer motion is the breeze, embers and ripples on a chosen answer.")
        }

        Section {
          slider("Tallying time", value: $settings.tallyDuration, in: 0.5...6, unit: "s")
          slider("Blend threshold", value: $settings.blendThreshold, in: 0.5...0.95, format: .percent.precision(.fractionLength(0)))
        } header: {
          Text("Results")
        } footer: {
          Text("A second or third dosha is shown as leading when it scores at least this share of the top dosha. Lower values show blended results more often.")
        }

        Section {
          Button("Clear Saved Progress", role: .destructive) {
            store.clear()
          }
          .disabled(store.saved == nil)
          Button("Restore Default Settings") {
            settings.resetToDefaults()
          }
        }
      }
      .scrollContentBackground(.hidden)
      .background(TodaySky(obstacles: []))
      .font(.manrope(16, relativeTo: .body))
      .navigationTitle("Settings")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          SoftDoneButton { dismiss() }
        }
        .sharedBackgroundVisibility(.hidden)
      }
    }
  }

  private func preview(_ scores: [Dosha: Int]) {
    dismiss()
    onPreview(Constitution(scores: scores, date: .now))
  }

  private func slider(_ title: String, value: Binding<Double>, in range: ClosedRange<Double>, unit: String) -> some View {
    slider(title, value: value, in: range, label: Text("\(value.wrappedValue, format: .number.precision(.fractionLength(1))) \(unit)"))
  }

  private func slider(_ title: String, value: Binding<Double>, in range: ClosedRange<Double>, format: FloatingPointFormatStyle<Double>.Percent) -> some View {
    slider(title, value: value, in: range, label: Text(value.wrappedValue, format: format))
  }

  private func slider(_ title: String, value: Binding<Double>, in range: ClosedRange<Double>, label: Text) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(title)
        Spacer()
        label
          .foregroundStyle(Palette.softInk)
          .monospacedDigit()
      }
      Slider(value: value, in: range) {
        Text(title)
      }
    }
  }
}
