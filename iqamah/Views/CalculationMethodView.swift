import SwiftUI
import IqamahCore

struct CalculationMethodView: View {
    @Binding var selectedMethod: CalculationMethod
    @Binding var selectedAsrMethod: AsrJuristicMethod

    @ObservedObject private var settings = SettingsManager.shared
    let onConfirm: () -> Void
    let onBack: () -> Void // US-0027

    var body: some View {
        VStack(spacing: 0) {
            // ── Step indicator (US-0027) ────────────────────────────
            StepIndicator(current: 2, total: 2)
                .padding(.top, 28)
                .padding(.bottom, 4)

            VStack(spacing: 20) {
                Text("Calculation Settings")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Select the calculation method used in your region.")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .font(.subheadline)

                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Calculation Method")
                            .font(.headline)
                        Text("Different organisations use different angles for Fajr and Isha.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Picker("Calculation Method", selection: $selectedMethod) {
                            ForEach(CalculationMethod.allCases) { method in
                                Text(method.displayName(language: SettingsManager.shared.appLanguage)).tag(method)
                            }
                        }
                        .labelsHidden()
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Asr Calculation")
                            .font(.headline)
                        Text("The Hanafi school uses a different shadow length calculation.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Picker("Asr Method", selection: $selectedAsrMethod) {
                            ForEach(AsrJuristicMethod.allCases) { method in
                                Text(method.displayName(language: SettingsManager.shared.appLanguage)).tag(method)
                            }
                        }
                        .labelsHidden()
                        #if os(macOS)
                            .pickerStyle(.radioGroup)
                        #else
                            .pickerStyle(.segmented)
                        #endif
                    }
                }
                .frame(maxWidth: 400)
                .padding()
                #if os(macOS)
                    .background(Color(nsColor: .controlBackgroundColor))
                #else
                    .background(Color(.secondarySystemBackground))
                #endif
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)

            Spacer()

            // ── Navigation buttons ──────────────────────────────────
            HStack {
                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button(action: onConfirm) {
                    Text("Continue")
                        .frame(minWidth: 100)
                }
                .buttonStyle(.borderedProminent)
                .tint(.appGold)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 28)
        }
        .frame(minWidth: 450, minHeight: 420)
    }
}
