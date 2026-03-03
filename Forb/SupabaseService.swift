//
//  SupabaseService.swift
//  Forb
//

import Foundation
import Supabase

struct ProfileRow: Codable {
    let id: UUID
    var isLinked: Bool
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case isLinked = "is_linked"
        case updatedAt = "updated_at"
    }
}

struct VibeStateRow: Codable {
    let id: UUID
    let userId: UUID
    var vibe: String
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case vibe
        case updatedAt = "updated_at"
    }
}

private struct ProfileUpdatePayload: Encodable {
    let isLinked: Bool
    let updatedAt: String
    enum CodingKeys: String, CodingKey {
        case isLinked = "is_linked"
        case updatedAt = "updated_at"
    }
}

private struct VibeStateUpsertPayload: Encodable {
    let userId: String
    let vibe: String
    let updatedAt: String
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case vibe
        case updatedAt = "updated_at"
    }
}

enum SupabaseService {
    /// Sign in anonymously so we have a user id for RLS.
    static func signInAnonymously() async throws {
        try await supabase.auth.signInAnonymously()
    }

    /// Fetch profile and vibe for current user.
    static func fetchProfileAndVibe() async throws -> (isLinked: Bool, vibe: VibeState) {
        let session = try await supabase.auth.session
        let uid = session.user.id
        let profile: ProfileRow = try await supabase
            .from("profiles")
            .select()
            .eq("id", value: uid)
            .single()
            .execute()
            .value
        let vibeRow: VibeStateRow = try await supabase
            .from("vibe_state")
            .select()
            .eq("user_id", value: uid)
            .single()
            .execute()
            .value
        let vibe: VibeState = vibeRow.vibe == "cooked" ? .cooked : .thriving
        return (profile.isLinked, vibe)
    }

    /// Set linked flag and optionally vibe.
    static func setLinked(_ linked: Bool, vibe: VibeState = .thriving) async throws {
        let uid = try await supabase.auth.session.user.id
        let payload = ProfileUpdatePayload(
            isLinked: linked,
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
        try await supabase.from("profiles").update(payload).eq("id", value: uid).execute()
        try await setVibe(vibe)
    }

    /// Update vibe for current user.
    static func setVibe(_ vibe: VibeState) async throws {
        let uid = try await supabase.auth.session.user.id
        let value = vibe == .cooked ? "cooked" : "thriving"
        let payload = VibeStateUpsertPayload(
            userId: uid.uuidString.lowercased(),
            vibe: value,
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
        try await supabase.from("vibe_state").upsert(payload, onConflict: "user_id").execute()
    }
}
