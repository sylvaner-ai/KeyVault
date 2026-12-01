import AppKit
import SwiftUI
import LokaliteCore

/// Export sheet: the selected environment as a plaintext `.env`, or the whole
/// vault as a passphrase-encrypted archive. The result screen states where the
/// file went, how many items it holds, and what was left out.
struct ExportView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private enum Kind: String, CaseIterable, Identifiable {
        case envFile = "Environment (.env)"
        case archive = "Whole vault (encrypted)"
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
        case .envFile:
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
        .frame(width: 460)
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
            case .envFile: envSection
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
                Text("\(project.name) · \(vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? "Default") · \(vault.secrets.count) secrets")
                    .font(.subheadline)
            } else {
                Text("Select a project first.").foregroundStyle(.secondary)
            }
            Text("The file contains your secret values in clear text. Delete it once you are done. Secrets that require approval are not included.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("I understand this file is not encrypted", isOn: $confirmedPlaintext)
        }
    }

    private var archiveSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Every project, environment and secret, encrypted with a passphrase you choose (Argon2id + AES-256-GCM). Secrets that require approval are not included.")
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
            if !report.skippedNames.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(report.skippedNames.count) secrets left out (approval required):")
                        .font(.caption.weight(.medium))
                    Text(report.skippedNames.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(.orange)
            }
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
        case .envFile:
            let project = vault.selectedProject?.name ?? "secrets"
            let env = vault.selectedEnvironment?.name ?? vault.selectedProject?.activeEnvironment ?? "Default"
            panel.nameFieldStringValue = "\(project)-\(env).env"
            panel.message = "Choose where to save the plaintext .env file."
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
            case .envFile:
                report = try vault.exportSelectedEnvironment(to: url)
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
