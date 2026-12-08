import IqamahCore
import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
        return b.isEmpty ? v : "\(v) (\(b))"
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── Header: app icon, brand, version ─────────────────────
            VStack(spacing: 8) {
                #if os(macOS)
                    Image(nsImage: NSApplication.shared.applicationIconImage)
                        .resizable()
                        .frame(width: 72, height: 72)
                        .shadow(color: Color.primary.opacity(0.15), radius: 4, x: 0, y: 2)
                #endif
                BrandTitle(size: 30)
                    .foregroundStyle(LinearGradient(
                        colors: [Color.appGoldDim, Color(red: 0.85, green: 0.65, blue: 0.13)],
                        startPoint: .top, endPoint: .bottom
                    ))
                Text("Version \(appVersion)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 36)
            .padding(.bottom, 4)

            // ── Content ──────────────────────────────────────────────
            VStack(spacing: 20) {
                // Author
                VStack(spacing: 4) {
                    Text("Implemented by")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Kamal Syed")
                        .font(.title3.weight(.semibold))
                }

                // Links — literal URL strings cannot fail to parse
                HStack(spacing: 10) {
                    Link(destination: URL(string: "https://github.com/ksyed0/iqamah")!) {
                        Label("GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                    Link(destination: URL(string: "https://www.fablesoft.biz/products/iqamah/support")!) {
                        Label("Support", systemImage: "questionmark.circle")
                    }
                    Link(destination: URL(string: "https://www.fablesoft.biz/products/iqamah/privacy")!) {
                        Label("Privacy", systemImage: "lock.shield")
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Divider()

                // Charity message
                VStack(spacing: 8) {
                    Text("A Free App for the Community")
                        .font(.headline)
                        .multilineTextAlignment(.center)

                    // One literal (not `+`-joined) so it is a LocalizedStringKey and reaches the catalog.
                    Text(
                        // swiftlint:disable:next line_length
                        "Iqamah is free and open source. If it brings you benefit, please consider donating to a worthy cause in your community — your local mosque, a food bank, or any charity you trust."
                    )
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 8)

                Divider()
            }
            .padding(.horizontal, 28)
            .padding(.top, 24)
            .padding(.bottom, 8)

            // ── Close button ─────────────────────────────────────────
            Button("Close") { dismiss() }
                .buttonStyle(.bordered)
                .controlSize(.regular)
                .keyboardShortcut(.escape, modifiers: [])
                .padding(.bottom, 24)
        }
        .frame(width: 380)
        .background {
            Rectangle().fill(.regularMaterial)
        }
    }
}
