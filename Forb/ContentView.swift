//
//  ContentView.swift
//  Forb
//

import SwiftUI

struct ContentView: View {
    @StateObject private var app = AppState.shared
    @State private var showConnectSheet = false
    @State private var showShareSheet = false
    @State private var showBankLinkURLSheet = false
    @State private var shareText = ""

    var body: some View {
        ZStack {
            Theme.voidBg.ignoresSafeArea()
            if true { NoiseOverlay() }
            VignetteOverlay()

            VStack(spacing: 0) {
                header
                Spacer(minLength: 24)
                orbSection
                Spacer(minLength: 32)
                statusSection
                Spacer(minLength: 48)
            }
            .padding(.horizontal, 24)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showConnectSheet) {
            ConnectBankSheet(onDismiss: { showConnectSheet = false })
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareText])
        }
        .sheet(isPresented: $showBankLinkURLSheet) {
            BankLinkURLSheet(onDismiss: { showBankLinkURLSheet = false })
        }
        .onOpenURL { url in
            if url.scheme == "forb", url.host == "linked" {
                app.markLinked()
            }
        }
    }

    private var header: some View {
        HStack {
            Text("FORB")
                .font(.system(size: 10, weight: .bold))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Menu {
                Button("Set bank link URL…") {
                    showBankLinkURLSheet = true
                }
                if app.isLinked {
                    Button("Disconnect bank", role: .destructive) {
                        app.disconnect()
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 18))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.top, 24)
    }

    private var orbSection: some View {
        OrbView(vibe: app.vibe, size: orbSize)
    }

    private var orbSize: CGFloat {
        let w = UIScreen.main.bounds.width - 48
        return min(w * 0.8, 320)
    }

    private var statusSection: some View {
        VStack(spacing: 16) {
            Text(app.vibe.statusLabel)
                .font(.system(size: 11, weight: .medium))
                .tracking(0.5)
                .textCase(.uppercase)
                .foregroundStyle(app.vibe == .cooked ? Theme.thermalRed : .white.opacity(0.6))

            Text(app.vibe.statusMessage)
                .font(.system(size: 14, weight: .regular))
                .tracking(0.2)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: 200)

            if app.isLinked {
                Button("Share resonance") {
                    shareText = "My Forb vibe is \(app.vibe == .thriving ? "thriving" : "cooked") today. — Forb"
                    showShareSheet = true
                }
                .font(.system(size: 11, weight: .medium))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 0).strokeBorder(.white.opacity(0.1), lineWidth: 1))
                .padding(.top, 16)
            } else {
                Button("Link bank") {
                    showConnectSheet = true
                }
                .font(.system(size: 11, weight: .medium))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(.white.opacity(0.05))
                .overlay(RoundedRectangle(cornerRadius: 0).strokeBorder(.white.opacity(0.1), lineWidth: 1))
                .padding(.top, 16)
            }
        }
        .padding(.bottom, 48)
    }
}

struct NoiseOverlay: View {
    var body: some View {
        Canvas { context, size in
            for x in stride(from: 0, to: size.width, by: 4) {
                for y in stride(from: 0, to: size.height, by: 4) {
                    let r = Double.random(in: 0.3...0.7)
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)), with: .color(.white.opacity(r * 0.08)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct VignetteOverlay: View {
    var body: some View {
        RadialGradient(colors: [.clear, Theme.voidBg.opacity(0.3), Theme.voidBg], center: .center, startRadius: 80, endRadius: 500)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

struct ConnectBankSheet: View {
    let onDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var app = AppState.shared
    @State private var isConnecting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.voidBg.ignoresSafeArea()
                VStack(spacing: 28) {
                    Text("Connect your bank to see your balance as a single orb. No numbers, no charts—just the vibe.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    if let msg = errorMessage {
                        Text(msg)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.thermalRed)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Button {
                        startConnect()
                    } label: {
                        if isConnecting {
                            ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white)).scaleEffect(0.9)
                                .frame(minWidth: 200, minHeight: 44)
                        } else {
                            Text("Connect bank")
                                .font(.system(size: 11, weight: .medium))
                                .textCase(.uppercase)
                                .tracking(1)
                                .foregroundStyle(.white)
                                .frame(minWidth: 200, minHeight: 44)
                        }
                    }
                    .disabled(isConnecting)
                    .background(.white.opacity(0.12))
                    .overlay(RoundedRectangle(cornerRadius: 0).strokeBorder(.white.opacity(0.2), lineWidth: 1))
                }
            }
            .navigationTitle("Link bank")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                        onDismiss()
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
            }
        }
        .onChange(of: app.isLinked) { _, linked in
            if linked {
                dismiss()
                onDismiss()
            }
        }
    }

    private func startConnect() {
        errorMessage = nil
        isConnecting = true
        if let url = BankLinkConfig.connectURL {
            UIApplication.shared.open(url)
            isConnecting = false
        } else {
            Task {
                try? await Task.sleep(nanoseconds: 400_000_000)
                await MainActor.run {
                    isConnecting = false
                    app.markLinked()
                }
            }
        }
    }
}

struct BankLinkURLSheet: View {
    let onDismiss: () -> Void
    @State private var urlString: String = BankLinkConfig.connectURLString
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.voidBg.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 12) {
                    Text("When you tap Connect bank, the app will open this URL (e.g. your Plaid Link or backend). Leave empty to skip and mark as linked.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                    TextField("https://…", text: $urlString)
                        .textFieldStyle(.plain)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .focused($isFieldFocused)
                        .padding(12)
                        .background(.white.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.white.opacity(0.2), lineWidth: 1))
                        .foregroundStyle(.white)
                }
                .padding(24)
            }
            .navigationTitle("Bank link URL")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onDismiss()
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        BankLinkConfig.setConnectURL(urlString)
                        onDismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
        }
        .onAppear {
            urlString = BankLinkConfig.connectURLString
            isFieldFocused = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView()
}
