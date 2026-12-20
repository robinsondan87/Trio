import Foundation
import SwiftUI

// MARK: - Carbs Input View

struct CarbsInputView: View {
    @Binding var navigationPath: NavigationPath
    @State private var carbsAmount: Double = 0.0 // Needs to be Double due to .digitalCrownRotation() stride
    @FocusState private var isCrownFocused: Bool // Manage crown focus
    @State private var editingNote = false
    @State private var draftNote = ""
    @State private var editingReminder = false
    @State private var draftMinutes = 0

    let state: WatchState
    let continueToBolus: Bool

    private var effectiveCarbsLimit: Double {
        Double(truncating: state.maxCarbs as NSNumber)
    }

    var trioBackgroundColor = LinearGradient(
        gradient: Gradient(colors: [Color.bgDarkBlue, Color.bgDarkerDarkBlue]),
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        let buttonLabel = continueToBolus ? String(localized: "Proceed", comment: "Button Label to Proceed to Bolus on Watch") :
            String(localized: "Log Carbs", comment: "Button Label to Log Carbs on Watch")

        // TODO: introduce meal setting fpu enablement to conditional handle FPU
        VStack {
            Spacer()

            HStack {
                // "-" Button
                Button(action: {
                    if carbsAmount > 0 {
                        carbsAmount < 5 ? carbsAmount = 0 : (carbsAmount -= 5)
                    }
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .tint(.orange)
                }
                .buttonStyle(.borderless)
                .disabled(carbsAmount <= 0)

                Spacer()

                // Display the current carb amount
                Text(String(format: "%.0f \(String(localized: "g", comment: "gram of carbs"))", carbsAmount))
                    .fontWeight(.bold)
                    .font(.system(.title2, design: .rounded))
                    .foregroundColor(carbsAmount > 0.0 && carbsAmount >= effectiveCarbsLimit ? .loopRed : .primary)
                    .focusable(true)
                    .focused($isCrownFocused)
                    .digitalCrownRotation(
                        $carbsAmount,
                        from: 0,
                        through: effectiveCarbsLimit,
                        by: 1,
                        sensitivity: .medium,
                        isContinuous: false,
                        isHapticFeedbackEnabled: true
                    )

                Spacer()

                // "+" Button
                Button(action: {
                    carbsAmount = min(effectiveCarbsLimit, carbsAmount + 5)
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .tint(.orange)
                }
                .buttonStyle(.borderless)
                .disabled(carbsAmount >= effectiveCarbsLimit)
            }.padding(.horizontal)

            if state.mealReminderEnabled {
                Button {
                    draftMinutes = state.mealReminderMinutes
                    editingReminder = true
                } label: {
                    HStack {
                        Image(systemName: "timer")
                        if state.mealReminderMinutes > 0 {
                            Text("\(state.mealReminderMinutes) min")
                        } else {
                            Text("Remind Me to Eat")
                        }
                    }
                    .font(.footnote)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.borderless)
                .tint(.orange)
            } else {
                Text("Carbohydrates")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.bottom)
            }

            Spacer()

            if carbsAmount > 0.0 && carbsAmount >= effectiveCarbsLimit {
                Text("Carbs Limit Reached!")
                    .font(.footnote)
                    .foregroundColor(.loopRed)
            }

            Button(buttonLabel) {
                if continueToBolus {
                    state.carbsAmount = Int(min(carbsAmount, effectiveCarbsLimit))
                    navigationPath.append(NavigationDestinations.bolusInput)
                } else {
                    state.sendCarbsEntry(Int(min(carbsAmount, effectiveCarbsLimit)))
                    navigationPath.append(NavigationDestinations.acknowledgmentPending)
                }
            }
            .buttonStyle(.bordered)
            .tint(.orange)
            .disabled(!(carbsAmount > 0.0) || carbsAmount > effectiveCarbsLimit)
        }
        .background(trioBackgroundColor)
        // The entry's 2 min clock restarts whenever the user touches it
        .onAppear { state.markEntryEdited() }
        .onChange(of: carbsAmount) { state.markEntryEdited() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    draftNote = state.mealNote
                    editingNote = true
                } label: {
                    Image(systemName: state.mealNote.isEmpty ? "square.and.pencil" : "note.text")
                }
                .tint(.orange)
                .accessibilityLabel(state.mealNote.isEmpty ? Text("Add meal note") : Text("Edit meal note"))
            }
        }
        .sheet(isPresented: $editingReminder, onDismiss: { isCrownFocused = true }) {
            NavigationStack {
                Picker("Remind Me to Eat", selection: $draftMinutes) {
                    Text("Off").tag(0)
                    ForEach(1 ... 60, id: \.self) { minute in
                        Text("\(minute) min").tag(minute)
                    }
                }
                .pickerStyle(.wheel)
                .labelsHidden()
                .navigationTitle("Meal timer")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { editingReminder = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            state.mealReminderMinutes = state.mealReminderEnabled ? draftMinutes : 0
                            editingReminder = false
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $editingNote, onDismiss: { isCrownFocused = true }) {
            NavigationStack {
                ScrollView {
                    TextField("Meal note", text: $draftNote)
                    if !draftNote.isEmpty {
                        Text(draftNote).font(.footnote)
                    }
                    Button("Save") {
                        state.mealNote = WatchMealNote.normalized(draftNote) ?? ""
                        editingNote = false
                    }
                    .disabled(draftNote.count > 200)
                    if draftNote.count > 200 {
                        Text("Maximum 200 characters").font(.footnote)
                    }
                }
                .navigationTitle("Meal note")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { editingNote = false }
                    }
                }
            }
        }
    }
}
