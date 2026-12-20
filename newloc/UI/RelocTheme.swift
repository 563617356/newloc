import SwiftUI
import UIKit

/// Unified visual tokens, surface styles, and haptic helpers for newloc.
///
/// Design language: "precision instrument". An electric-cyan primary with
/// signal-state glows, cool glass panels and hairline strokes — the visual
/// grammar of a telemetry / navigation console. Glows are appearance-aware so
/// they read as a soft halo in dark mode and stay clean in light mode.
enum RelocTheme {
    // MARK: - Primary (electric cyan)

    static let accent = Color(red: 0.05, green: 0.55, blue: 0.63)
    static let accentDeep = Color(red: 0.03, green: 0.34, blue: 0.44)
    /// Bright highlight used for halos and active-state glows.
    static let accentBright = Color(red: 0.12, green: 0.80, blue: 0.88)

    // MARK: - Signal states

    static let emerald = Color(red: 0.10, green: 0.78, blue: 0.50)
    static let amber = Color(red: 0.98, green: 0.66, blue: 0.16)
    static let crimson = Color(red: 0.95, green: 0.26, blue: 0.38)

    // MARK: - Neutral supporting tones

    static let slate = Color(red: 0.32, green: 0.43, blue: 0.53)
    static let violet = Color(red: 0.52, green: 0.38, blue: 0.88)
    static let teal = Color(red: 0.08, green: 0.58, blue: 0.62)

    // MARK: - Gradients

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [accent, accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var emeraldGradient: LinearGradient {
        LinearGradient(
            colors: [emerald, Color(red: 0.06, green: 0.55, blue: 0.36)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var crimsonGradient: LinearGradient {
        LinearGradient(
            colors: [crimson, Color(red: 0.70, green: 0.14, blue: 0.26)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var amberGradient: LinearGradient {
        LinearGradient(
            colors: [amber, Color(red: 0.75, green: 0.44, blue: 0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Haptics

    static func hapticLight() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func hapticMedium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func hapticSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

/// Cool glass panel with a cyan-tinted hairline edge — reads as an instrument
/// surface rather than a generic frosted card.
struct RelocGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 15

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.28), RelocTheme.accent.opacity(0.18), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.7
                    )
            )
            .shadow(color: .black.opacity(0.12), radius: 20, y: 9)
    }
}

extension View {
    func relocGlassCard(cornerRadius: CGFloat = 20, padding: CGFloat = 15) -> some View {
        modifier(RelocGlassCard(cornerRadius: cornerRadius, padding: padding))
    }

    @ViewBuilder
    func relocOnChange<V: Equatable>(of value: V, perform action: @escaping (V) -> Void) -> some View {
        if #available(iOS 17.0, *) {
            self.onChange(of: value) { _, newValue in
                action(newValue)
            }
        } else {
            self.onChange(of: value, perform: action)
        }
    }
}

/// Compact pill-shaped floating icon button for the map HUD.
struct MapHUDIconButton: View {
    let systemName: String
    var isActive: Bool = false
    var activeColor: Color = RelocTheme.accent
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button {
            RelocTheme.hapticLight()
            action()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isActive ? .white : .primary)
                .frame(width: 42, height: 42)
                .background(
                    Group {
                        if isActive {
                            Circle().fill(activeColor)
                        } else {
                            Circle().fill(.regularMaterial)
                        }
                    }
                )
                .overlay(
                    Circle()
                        .strokeBorder(Color.white.opacity(isActive ? 0.28 : 0.16), lineWidth: 0.7)
                )
                .shadow(color: isActive ? activeColor.opacity(colorScheme == .dark ? 0.50 : 0.22) : .black.opacity(0.10), radius: isActive ? 12 : 8, y: 3)
        }
    }
}

/// Primary capsule CTA button. `glowColor` tunes the halo to match its gradient
/// so a stop (red) or resume (green) action glows in its own signal color.
struct RelocPrimaryButton: View {
    let title: String
    let systemImage: String
    var gradient: LinearGradient = RelocTheme.accentGradient
    var glowColor: Color = RelocTheme.accentBright
    var disabled: Bool = false
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button {
            RelocTheme.hapticMedium()
            action()
        } label: {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.subheadline.weight(.bold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(disabled ? LinearGradient(colors: [RelocTheme.slate.opacity(0.45), RelocTheme.slate.opacity(0.45)], startPoint: .top, endPoint: .bottom) : gradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.6)
            )
            .shadow(color: disabled ? .clear : glowColor.opacity(colorScheme == .dark ? 0.45 : 0.20), radius: 11, y: 4)
        }
        .disabled(disabled)
    }
}

/// Settings-style rounded icon badge. Solid muted fill; color is inherited from
/// the theme tokens passed in by each row.
struct SettingsIconBadge: View {
    let systemName: String
    let color: Color

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(color, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// Signal-state dot with an appearance-aware glow halo for live NMEA states.
struct PulsingStatusDot: View {
    let color: Color
    let isPulsing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var pulse = false

    var body: some View {
        ZStack {
            if isPulsing && !reduceMotion {
                Circle()
                    .fill(color.opacity(0.35))
                    .frame(width: 15, height: 15)
                    .scaleEffect(pulse ? 1.4 : 0.75)
                    .opacity(pulse ? 0.0 : 0.85)
                    .animation(.easeOut(duration: 1.25).repeatForever(autoreverses: false), value: pulse)
            }
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .shadow(color: color.opacity(colorScheme == .dark ? 0.9 : 0.5), radius: colorScheme == .dark ? 7 : 4)
        }
        .frame(width: 16, height: 16)
        .onAppear {
            if isPulsing && !reduceMotion { pulse = true }
        }
        .relocOnChange(of: isPulsing) { active in
            pulse = active && !reduceMotion
        }
        .relocOnChange(of: reduceMotion) { reduced in
            pulse = isPulsing && !reduced
        }
    }
}
