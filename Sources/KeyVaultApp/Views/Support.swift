import SwiftUI
import KeyVaultCore

// MARK: - Identifiable

extension Secret: Identifiable {}
extension Project: Identifiable {}
extension VaultEnvironment: Identifiable {}

// MARK: - Style

extension Color {
    /// Vert KeyVault, utilisé comme teinte de toute l'interface.
    static let brand = Color(red: 0.122, green: 0.541, blue: 0.298)
}

enum Mask {
    /// Longueur fixe : ne révèle rien sur la taille de la valeur.
    static let text = "••••••••••••"
}

extension Font {
    static let secretName = Font.system(.body, design: .monospaced)
    static let secretValue = Font.system(.callout, design: .monospaced)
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
