//
//  VibeState.swift
//  Forb
//

import SwiftUI

/// The orb's mood: thriving (saving / steady) vs cooked (overspending / stressed).
enum VibeState: String, CaseIterable {
    case thriving  // Sky blue, steady, glowing
    case cooked    // Hazy neon red, vibrating

    var statusLabel: String {
        switch self {
        case .thriving: return "Flow State: Optimal"
        case .cooked: return "Critical Failure"
        }
    }

    var statusMessage: String {
        switch self {
        case .thriving: return "Seek out what magnifies your spirit"
        case .cooked: return "Consumption exceeds capacity. Stabilize."
        }
    }
}
