//
//  AppState.swift
//  Forb
//

import SwiftUI

final class AppState: ObservableObject {
    static let shared = AppState()
    private let linkedKey = "forb.isLinked"

    @Published var isLinked: Bool {
        didSet {
            UserDefaults.standard.set(isLinked, forKey: linkedKey)
            if SupabaseConfig.isConfigured {
                Task { try? await SupabaseService.setLinked(isLinked, vibe: vibe) }
            }
        }
    }
    @Published var vibe: VibeState {
        didSet {
            if SupabaseConfig.isConfigured {
                Task { try? await SupabaseService.setVibe(vibe) }
            }
        }
    }
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        self.isLinked = UserDefaults.standard.bool(forKey: linkedKey)
        self.vibe = .thriving
        if SupabaseConfig.isConfigured {
            Task { await syncFromSupabase() }
        }
    }

    /// Load profile and vibe from Supabase (call after sign-in).
    func syncFromSupabase() async {
        await MainActor.run { isLoading = true }
        defer { Task { @MainActor in isLoading = false } }
        do {
            _ = try await supabase.auth.session
        } catch {
            do {
                try await SupabaseService.signInAnonymously()
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
                return
            }
        }
        do {
            let (linked, v) = try await SupabaseService.fetchProfileAndVibe()
            await MainActor.run {
                isLinked = linked
                vibe = v
                errorMessage = nil
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    func markLinked() {
        isLinked = true
        errorMessage = nil
        vibe = .thriving
    }

    func disconnect() {
        isLinked = false
        vibe = .thriving
        errorMessage = nil
        if SupabaseConfig.isConfigured {
            Task { try? await SupabaseService.setLinked(false) }
        }
    }

    func setVibe(_ newVibe: VibeState) {
        vibe = newVibe
    }
}

enum BankLinkConfig {
    private static let userDefaultsKey = "forb.bankLinkURL"

    /// Bank link URL: in-app setting (UserDefaults) overrides Info.plist and environment.
    static var connectURL: URL? {
        let s = UserDefaults.standard.string(forKey: userDefaultsKey)
            .flatMap { $0.isEmpty ? nil : $0 }
            ?? (Bundle.main.object(forInfoDictionaryKey: "BankLinkURL") as? String)
            ?? ProcessInfo.processInfo.environment["FORB_BANK_LINK_URL"]
        return s.flatMap { URL(string: $0.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }

    /// Current URL as string (for editing). Prefer in-app value, then Info/env.
    static var connectURLString: String {
        if let s = UserDefaults.standard.string(forKey: userDefaultsKey), !s.isEmpty { return s }
        if let s = Bundle.main.object(forInfoDictionaryKey: "BankLinkURL") as? String { return s }
        if let s = ProcessInfo.processInfo.environment["FORB_BANK_LINK_URL"] { return s }
        return ""
    }

    static func setConnectURL(_ urlString: String?) {
        let trimmed = urlString?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let s = trimmed, !s.isEmpty {
            UserDefaults.standard.set(s, forKey: userDefaultsKey)
        } else {
            UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        }
    }
}
