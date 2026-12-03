import AppKit
import SwiftUI
import KeyVaultCore

/// Export du coffre entier en archive chiffrée par mot de passe (Réglages > Sauvegardes).
/// L'export de projets en `.env` se fait depuis la barre latérale : voir `ExportView`.
struct ArchiveExportView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    @State private var passphrase = ""
    @State private var confirmation = ""
    @State private var isWorking = false
    @State private var failure: String?
    @State private var report: VaultViewModel.ExportReport?

    private var passphraseProblem: String? {
        if passphrase.isEmpty { return nil }
        if passphrase.count < 12 { return "Utilisez au moins 12 caractères." }
        if !confirmation.isEmpty && confirmation != passphrase { return "Les mots de passe ne correspondent pas." }
        return nil
    }

    private var canExport: Bool {
        !isWorking && passphrase.count >= 12 && passphrase == confirmation
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Exporter le coffre entier").font(.headline)

            if let report {
                resultView(report)
            } else {
                formView
            }
        }
        .padding(20)
        .frame(width: 540)
    }

    private var formView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tous les projets, environnements et secrets, chiffrés avec un mot de passe de votre choix (Argon2id + AES-256-GCM).")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            SecureField("Mot de passe (12 caractères ou plus)", text: $passphrase)
            SecureField("Répétez le mot de passe", text: $confirmation)
            if let problem = passphraseProblem {
                Text(problem).font(.caption).foregroundStyle(.orange)
            }
            Text("Sans ce mot de passe, l'archive ne peut pas être restaurée. Il n'est enregistré nulle part.")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let failure {
                Text(failure)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(isWorking ? "Calcul…" : "Exporter…") { export() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
                    .disabled(!canExport)
            }
        }
    }

    private func resultView(_ report: VaultViewModel.ExportReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Export terminé", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("\(report.itemCount) secrets · \(report.detail)")
                .font(.subheadline)
            Text(report.destination.path)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .truncationMode(.middle)
                .textSelection(.enabled)
            HStack {
                Button("Afficher dans le Finder") {
                    NSWorkspace.shared.activateFileViewerSelecting([report.destination])
                }
                Spacer()
                Button("Terminé") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
            }
        }
    }

    private func export() {
        failure = nil
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "keyvault-backup-\(formatter.string(from: Date())).keyvault"
        panel.message = "Choisissez où enregistrer l'archive chiffrée."
        guard panel.runModal() == .OK, let url = panel.url else { return }

        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                report = try await vault.exportFullArchive(passphrase: passphrase, to: url)
                passphrase = ""
                confirmation = ""
            } catch {
                failure = "L'export a échoué, rien n'a été écrit : \(error.localizedDescription)"
            }
        }
    }
}
