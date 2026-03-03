//
//  OrbView.swift
//  Forb
//
//  Color-shifting orb: Sky Blue (thriving) ↔ Hazy Neon Red (cooked).
//

import SwiftUI

struct OrbView: View {
    let vibe: VibeState
    let size: CGFloat

    @State private var morphPhase: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0
    @State private var pulseScale: CGFloat = 1

    @State private var cookedTick = 0

    var body: some View {
        ZStack {
            // Haze (outer glow)
            Circle()
                .fill(
                    RadialGradient(
                        colors: hazeColors,
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.7
                    )
                )
                .frame(width: size * 1.4, height: size * 1.4)
                .blur(radius: 60)
                .opacity(vibe == .cooked ? 0.5 : 0.4)
                .scaleEffect(vibe == .cooked ? pulseScale : 1)
                .animation(
                    vibe == .cooked
                        ? .easeInOut(duration: 0.5).repeatForever(autoreverses: true)
                        : .default,
                    value: pulseScale
                )

            // Core blob
            OrbCoreShape(phase: morphPhase, vibe: vibe)
                .fill(
                    LinearGradient(
                        colors: coreGradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .blur(radius: vibe == .cooked ? 25 : 20)
                .scaleEffect(coreScale)
                .opacity(0.85)

            // Internal highlight
            Circle()
                .fill(
                    RadialGradient(
                        colors: internalColors,
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.35
                    )
                )
                .frame(width: size * 0.7, height: size * 0.7)
                .blur(radius: 15)
                .rotationEffect(.degrees(morphPhase * 36))
        }
        .offset(x: vibe == .cooked ? shakeOffset : 0)
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                morphPhase = 1
            }
            if vibe == .cooked {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.12
                }
            }
        }
        .onChange(of: vibe) { _, newVibe in
            if newVibe == .cooked {
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.12
                }
                startShake()
            } else {
                pulseScale = 1
                shakeOffset = 0
            }
        }
        .onReceive(Timer.publish(every: 0.08, on: .main, in: .common).autoconnect()) { _ in
            if vibe == .cooked {
                cookedTick += 1
                shakeOffset = (cookedTick % 2 == 0 ? 1 : -1) * 2
            }
        }
    }

    private var hazeColors: [Color] {
        vibe == .cooked
            ? [Theme.thermalRed.opacity(0.8), Theme.thermalRed.opacity(0)]
            : [Theme.biolumBlue.opacity(0.6), Theme.biolumBlue.opacity(0)]
    }

    private var coreGradientColors: [Color] {
        if vibe == .cooked {
            return [Theme.thermalRed, Theme.cookedDark]
        }
        return [Theme.biolumBlue, Theme.biolumPurple]
    }

    private var internalColors: [Color] {
        if vibe == .cooked {
            return [Theme.thermalPink.opacity(0.9), Theme.thermalPink.opacity(0)]
        }
        return [.white.opacity(0.9), Theme.biolumCyan.opacity(0.8)]
    }

    private var coreScale: CGFloat {
        let base = 0.98 + (morphPhase * 0.04)
        return vibe == .cooked ? base * 1.02 : base
    }

    private func startShake() {
        cookedTick = 0
    }
}

// Blob shape that morphs over time
struct OrbCoreShape: Shape {
    var phase: CGFloat
    let vibe: VibeState

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let points = 64
        var path = Path()
        for i in 0..<points {
            let angle = (Double(i) / Double(points)) * 2 * .pi - .pi / 2
            let wobble = vibe == .cooked ? 0.12 : 0.08
            let r = radius * (1 + wobble * sin(angle * 3 + Double(phase) * .pi * 2))
            let x = center.x + r * cos(angle)
            let y = center.y + r * sin(angle)
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

#Preview("Thriving") {
    ZStack {
        Theme.voidBg.ignoresSafeArea()
        OrbView(vibe: .thriving, size: 280)
    }
    .preferredColorScheme(.dark)
}

#Preview("Cooked") {
    ZStack {
        Theme.voidBg.ignoresSafeArea()
        OrbView(vibe: .cooked, size: 280)
    }
    .preferredColorScheme(.dark)
}
