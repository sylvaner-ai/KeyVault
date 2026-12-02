import AppKit
import SwiftUI
import KeyVaultCore

// MARK: - Identifiable

extension Secret: Identifiable {}
extension Project: Identifiable {}
extension VaultEnvironment: Identifiable {}

// MARK: - Style

extension Color {
    /// Couleur qui change avec l'apparence (clair / sombre).
    static func dynamic(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let rgb = isDark ? dark : light
            return NSColor(srgbRed: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1)
        })
    }

    /// Vert émeraude KeyVault : la teinte de toute l'interface.
    static let brand = dynamic(light: (0.047, 0.576, 0.404), dark: (0.204, 0.827, 0.600))
    /// Vert profond, pour le bas des dégradés.
    static let brandDeep = dynamic(light: (0.020, 0.420, 0.314), dark: (0.075, 0.600, 0.439))
    /// Fond de la zone centrale : blanc teinté de menthe.
    static let canvasWash = dynamic(light: (0.969, 0.984, 0.976), dark: (0.067, 0.094, 0.082))
    /// Fond de la barre latérale.
    static let sidebarWash = dynamic(light: (0.918, 0.957, 0.937), dark: (0.086, 0.129, 0.108))
    /// Fond du panneau de détail et des cartes.
    static let cardWash = dynamic(light: (1.0, 1.0, 1.0), dark: (0.102, 0.141, 0.122))

    /// Haut et bas des boutons pleins : assez sombres pour un texte blanc, en clair comme en sombre.
    static let buttonTop = dynamic(light: (0.047, 0.576, 0.404), dark: (0.086, 0.545, 0.396))
    static let buttonBottom = dynamic(light: (0.020, 0.420, 0.314), dark: (0.047, 0.392, 0.282))

    /// Dégradé des boutons principaux.
    static var brandGradient: LinearGradient {
        LinearGradient(colors: [.buttonTop, .buttonBottom], startPoint: .top, endPoint: .bottom)
    }
}

/// Bouton principal : dégradé vert, texte blanc.
struct BrandButtonStyle: ButtonStyle {
    var fullWidth = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(Color.brandGradient, in: RoundedRectangle(cornerRadius: 8))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
    }
}

/// Bouton secondaire : fond de carte, fine bordure.
struct SoftButtonStyle: ButtonStyle {
    var role: ButtonRole?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.callout)
            .foregroundStyle(role == .destructive ? Color.red : Color.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity)
            .background(Color.cardWash, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.primary.opacity(0.12)))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Choix Dev / Prod : deux segments, le segment actif est plein vert.
struct EnvironmentSwitch: View {
    @Binding var selection: String
    var options = StandardEnvironment.all

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { name in
                Button {
                    selection = name
                } label: {
                    Text(name)
                        .font(.callout.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(selection == name ? Color.white : Color.primary)
                        .background(selection == name ? Color.brand : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .contain)
    }
}

enum Mask {
    /// Longueur fixe : ne révèle rien sur la taille de la valeur.
    static let text = "••••••••••••"
}

extension Font {
    static let secretName = Font.system(.body, design: .monospaced)
    static let secretValue = Font.system(.callout, design: .monospaced)
    static let secretNameCompact = Font.system(.callout, design: .monospaced)
    static let secretValueCompact = Font.system(size: 12, design: .monospaced)
}

extension String {
    /// Même règle que le cœur : lettres, chiffres et `_`, sans commencer par un chiffre.
    var isValidSecretName: Bool {
        range(of: "^[A-Za-z_][A-Za-z0-9_]*$", options: .regularExpression) != nil
    }
}

/// Pastille « Dev » / « Prod ».
struct EnvironmentPill: View {
    let name: String

    private var isDev: Bool { name == StandardEnvironment.dev }

    var body: some View {
        Text(name)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 1)
            .foregroundStyle(isDev ? Color.brand : Color.secondary)
            .background((isDev ? Color.brand : Color.secondary).opacity(0.15), in: Capsule())
    }
}

/// Retour visuel court après une copie.
struct CopiedToast: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.callout)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.regularMaterial, in: Capsule())
            .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
            .padding(.bottom, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
