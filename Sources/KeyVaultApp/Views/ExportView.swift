import AppKit
import SwiftUI
import KeyVaultCore

/// Export sheet: the selected environment as a plaintext `.env` or `.txt`, or the
/// whole vault as a passphrase-encrypted archive. The result screen states where
/// the file went and how many items it holds.
struct ExportView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private enum Kind: String, CaseIterable, Identifiable {
        case envFile = "Environnement (.env)"
        case txtFile = "Environnement (.txt)"
        case projectTxt = "Projet (.txt)"
        case allTxt = "Tous les projets (.txt)"
        case archive = "Coffre (chiffré)"
        var id: String { rawValue }
    }

    @State private var kind: Kind = .archive
    @State private var passphrase = ""
    @State private var confirmation = ""
    @State private var confirmedPlaintext = false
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
        guard !isWorking else { return false }
        switch kind {
        case .allTxt:
            return !vault.projects.isEmpty && confirmedPlaintext
        case .envFile, .txtFile, .projectTxt:
            return vault.selectedProject != nil && confirmedPlaintext
        case .archive:
            return passphrase.count >= 12 && passphrase == confirmation
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Exporter").font(.headline)

            if let report {
                resultView(report)
            } else {
                formView
            }
        }
        .padding(20)
        .frame(width: 540)
    }

    // MARK: Form

    private var formView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("", selection: $kind) {
                ForEach(Kind.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            switch kind {
            case .allTxt: allProjectsSection
            case .envFile, .txtFile, .projectTxt: envSection
            case .archive: archiveSection
            }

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
                Button("Exporter…") { export() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
                    .disabled(!canExport)
            }
        }
    }

    private var envSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let project = vault.selectedProject {
                if kind == .projectTxt {
                    Text("\(project.name) · \(vault.environments.count) environnements")
                        .font(.subheadline)
                } else {
                    Text("\(project.name) · \(vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? StandardEnvironment.prod) · \(vault.secrets.count) secrets")
                        .font(.subheadline)
                }
            } else {
                Text("Sélectionnez d'abord un projet.").foregroundStyle(.secondary)
            }
            Text("Le fichier contient vos valeurs en clair. Supprimez-le dès que vous avez fini.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("Je comprends que ce fichier n'est pas chiffré", isOn: $confirmedPlaintext)
        }
    }

    private var allProjectsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(vault.projects.count) projets, avec leurs environnements et leurs secrets, dans un seul fichier .txt. Vous pouvez le réimporter avec « Importer des projets… » (menu ⋯).")
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Text("Le fichier contient vos valeurs en clair. Supprimez-le dès que vous avez fini.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("Je comprends que ce fichier n'est pas chiffré", isOn: $confirmedPlaintext)
        }
    }

    private var archiveSection: some View {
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
        }
    }

    // MARK: Result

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

    // MARK: Action

    private func export() {
        failure = nil
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        switch kind {
        case .allTxt:
            panel.nameFieldStringValue = "keyvault-tous-les-projets.txt"
            panel.message = "Choisissez où enregistrer le fichier .txt en clair."
        case .projectTxt:
            panel.nameFieldStringValue = "\(vault.selectedProject?.name ?? "secrets").txt"
            panel.message = "Choisissez où enregistrer le fichier .txt en clair."
        case .envFile, .txtFile:
            let project = vault.selectedProject?.name ?? "secrets"
            let env = vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? StandardEnvironment.prod
            let ext = kind == .txtFile ? "txt" : "env"
            panel.nameFieldStringValue = "\(project)-\(env).\(ext)"
            panel.message = "Choisissez où enregistrer le fichier .\(ext) en clair."
        case .archive:
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd-HHmmss"
            panel.nameFieldStringValue = "keyvault-backup-\(formatter.string(from: Date())).keyvault"
            panel.message = "Choisissez où enregistrer l'archive chiffrée."
        }
        guard panel.runModal() == .OK, let url = panel.url else { return }

        isWorking = true
        Task { await perform(url) }
    }

    private func perform(_ url: URL) async {
        defer { isWorking = false }
        do {
            switch kind {
            case .allTxt:
                report = try vault.exportAllProjectsText(to: url)
            case .projectTxt:
                report = try vault.exportSelectedProject(to: url)
            case .envFile, .txtFile:
                report = try vault.exportSelectedEnvironment(to: url, format: kind == .txtFile ? .txt : .env)
            case .archive:
                report = try await vault.exportFullArchive(passphrase: passphrase, to: url)
                passphrase = ""
                confirmation = ""
            }
        } catch {
            failure = "L'export a échoué, rien n'a été écrit : \(error.localizedDescription)"
        }
    }
}
