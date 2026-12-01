import AppKit
import SwiftUI
import LokaliteCore

/// Export sheet: the selected environment as a plaintext `.env` or `.txt`, or the
/// whole vault as a passphrase-encrypted archive. The result screen states where
/// the file went and how many items it holds.
struct ExportView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private enum Kind: String, CaseIterable, Identifiable {
        case envFile = "Env (.env)"
        case txtFile = "Env (.txt)"
        case projectTxt = "Project (.txt)"
        case archive = "Vault (encrypted)"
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
        if passphrase.count < 12 { return "Use at least 12 characters." }
        if !confirmation.isEmpty && confirmation != passphrase { return "The passphrases do not match." }
        return nil
    }

    private var canExport: Bool {
        guard !isWorking else { return false }
        switch kind {
        case .envFile, .txtFile, .projectTxt:
            return vault.selectedProject != nil && confirmedPlaintext
        case .archive:
            return passphrase.count >= 12 && passphrase == confirmation
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Export").font(.headline)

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
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Export…") { export() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
                    .disabled(!canExport)
            }
        }
    }

    private var envSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let project = vault.selectedProject {
                if kind == .projectTxt {
                    Text("\(project.name) · \(vault.environments.count) environments")
                        .font(.subheadline)
                } else {
                    Text("\(project.name) · \(vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? "Default") · \(vault.secrets.count) secrets")
                        .font(.subheadline)
                }
            } else {
                Text("Select a project first.").foregroundStyle(.secondary)
            }
            Text("The file contains your secret values in clear text. Delete it once you are done.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("I understand this file is not encrypted", isOn: $confirmedPlaintext)
        }
    }

    private var archiveSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Every project, environment and secret, encrypted with a passphrase you choose (Argon2id + AES-256-GCM).")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            SecureField("Passphrase (12+ characters)", text: $passphrase)
            SecureField("Repeat the passphrase", text: $confirmation)
            if let problem = passphraseProblem {
                Text(problem).font(.caption).foregroundStyle(.orange)
            }
            Text("Without this passphrase the archive cannot be restored. It is not stored anywhere.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: Result

    private func resultView(_ report: VaultViewModel.ExportReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Export complete", systemImage: "checkmark.circle.fill")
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
                Button("Show in Finder") {
                    NSWorkspace.shared.activateFileViewerSelecting([report.destination])
                }
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
            }
        }
    }

    // MARK: Action

    private func export() {
        failure = nil
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        switch kind {
        case .projectTxt:
            panel.nameFieldStringValue = "\(vault.selectedProject?.name ?? "secrets").txt"
            panel.message = "Choose where to save the plaintext .txt file."
        case .envFile, .txtFile:
            let project = vault.selectedProject?.name ?? "secrets"
            let env = vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? "Default"
            let ext = kind == .txtFile ? "txt" : "env"
            panel.nameFieldStringValue = "\(project)-\(env).\(ext)"
            panel.message = "Choose where to save the plaintext .\(ext) file."
        case .archive:
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd-HHmmss"
            panel.nameFieldStringValue = "keyvault-backup-\(formatter.string(from: Date())).lokalite"
            panel.message = "Choose where to save the encrypted archive."
        }
        guard panel.runModal() == .OK, let url = panel.url else { return }

        isWorking = true
        defer { isWorking = false }
        do {
            switch kind {
            case .projectTxt:
                report = try vault.exportSelectedProject(to: url)
            case .envFile, .txtFile:
                report = try vault.exportSelectedEnvironment(to: url, format: kind == .txtFile ? .txt : .env)
            case .archive:
                report = try vault.exportFullArchive(passphrase: passphrase, to: url)
                passphrase = ""
                confirmation = ""
            }
        } catch {
            failure = "Export failed, nothing was written: \(error.localizedDescription)"
        }
    }
}
