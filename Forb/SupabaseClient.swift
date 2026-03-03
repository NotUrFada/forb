//
//  SupabaseClient.swift
//  Forb
//

import Foundation
import Supabase

enum SupabaseConfig {
    static var url: URL? {
        let s = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String
            ?? ProcessInfo.processInfo.environment["SUPABASE_URL"]
        return s.flatMap { URL(string: $0) }
    }

    static var anonKey: String? {
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String
            ?? ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"]
    }

    static var isConfigured: Bool { url != nil && !(anonKey?.isEmpty ?? true) }
}

let supabase = SupabaseClient(
    supabaseURL: SupabaseConfig.url ?? URL(string: "https://placeholder.supabase.co")!,
    supabaseKey: SupabaseConfig.anonKey ?? ""
)
