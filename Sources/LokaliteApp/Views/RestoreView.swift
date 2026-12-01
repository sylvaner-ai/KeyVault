import AppKit
import SwiftUI
import LokaliteCore

/// Restore a full-vault archive: pick the file, decrypt it, review what would
/// change, then apply. Nothing is written until the user confirms, and an
/// existing value is only replaced when the user chose to.
struct RestoreView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    /// Set when restoring an automatic backup: it is already decrypted by the vault key.
    private let preloaded: VaultArchivePayload?

    init(preloaded: VaultArchivePayload? = nil) {
        self.preloaded = preloaded
    }

    @State private var fileURL: URL?
    @State private var passphrase = ""
    @State private var payload: VaultArchivePayload?
    @State private var plan: ImportPlan?
    @State private var strategy: DuplicateStrategy = .ignore
    @State private var chosenKeys: Set<String> = []
    @State private var confirmOverwrite = false
    @State private var failure: String?
    @State private var summary: ArchiveImportSummary?

    private var overwriteKeys: Set<String> {
        guard let plan else { return [] }
        switch strategy {
        case .ignore: return []
        case .overwrite: return plan.conflictKeys
        case .choose: return plan.conflictKeys.intersection(chosenKeys)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(preloaded == nil ? "Restore from archive" : "Restore automatic backup").font(.headline)

            if let summary {
                resultView(summary)
            } else if let plan, let payload {
                previewView(plan: plan, payload: payload)
            } else {
                openView
            }
        }
        .padding(20)
        .frame(width: 480)
        .onAppear {
            if let preloaded, payload == nil {
                payload = preloaded
                plan = vault.planArchiveImport(preloaded)
                strategy = .overwrite
            }
        }
        .confirmationDialog(
            "Overwrite \(overwriteKeys.count) existing values?",
            isPresented: $confirmOverwrite,
            titleVisibility: .visible
        ) {
            Button("Overwrite and restore", role: .destructive) { apply() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Their current values will be replaced.")
        }
    }

    // MARK: Step 1 — open

    private var openView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button("Choose file…") { chooseFile() }
                Text(fileURL?.lastPathComponent ?? "No file selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            SecureField("Archive passphrase", text: $passphrase)
            Text("The archive is decrypted in memory only. You will see a preview before anything is changed.")
                .font(.caption)
                .foregroundStyle(.secondary)
            errorText
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Preview") { preview() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
                    .disabled(fileURL == nil || passphrase.isEmpty)
            }
        }
    }

    // MARK: Step 2 — preview

    private func previewView(plan: ImportPlan, payload: VaultArchivePayload) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(payload.projectCount) projects · \(payload.environmentCount) environments · \(payload.secretCount) secrets")
                .font(.subheadline)
            Text("\(plan.newCount) new · \(plan.unchangedCount) identical · \(plan.conflictCount) with a different value")
                .font(.caption)
                .foregroundStyle(.secondary)

            if plan.conflictCount > 0 {
                Picker("Duplicates", selection: $strategy) {
                    Text("Ignore").tag(DuplicateStrategy.ignore)
                    Text("Overwrite").tag(DuplicateStrategy.overwrite)
                    Text("Choose").tag(DuplicateStrategy.choose)
                }
                .pickerStyle(.segmented)

                List(plan.conflicts) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.name).font(.system(.body, design: .monospaced))
                            Text("\(item.project) · \(item.environment)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if strategy == .choose {
                            Toggle("Overwrite", isOn: binding(for: item.key))
                                .toggleStyle(.checkbox)
                        } else {
                            Text(strategy == .overwrite ? "Will be replaced" : "Kept")
                                .font(.caption)
                                .foregroundStyle(strategy == .overwrite ? .orange : .secondary)
                        }
                    }
                }
                .frame(height: 180)
            } else {
                Text("No existing value will be replaced.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            errorText
            HStack {
                if preloaded == nil {
                    Button("Back") {
                        self.payload = nil
                        self.plan = nil
                        chosenKeys = []
                        strategy = .ignore
                    }
                }
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Restore") {
                    if overwriteKeys.isEmpty { apply() } else { confirmOverwrite = true }
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .tint(Theme.brand)
                .disabled(plan.items.isEmpty)
            }
        }
    }

    // MARK: Step 3 — result

    private func resultView(_ summary: ArchiveImportSummary) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Restore complete", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("\(summary.added) added · \(summary.updated) replaced · \(summary.skipped) kept")
                .font(.subheadline)
            if summary.projectsCreated > 0 || summary.environmentsCreated > 0 {
                Text("\(summary.projectsCreated) projects and \(summary.environmentsCreated) environments created")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !summary.failedNames.isEmpty {
                Text("Not imported (invalid name): \(summary.failedNames.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
            }
        }
    }

    // MARK: Actions

    @ViewBuilder
    private var errorText: some View {
        if let failure {
            Text(failure)
                .font(.callout)
                .foregroundStyle(.red)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func binding(for key: String) -> Binding<Bool> {
        Binding(
            get: { chosenKeys.contains(key) },
            set: { isOn in
                if isOn { chosenKeys.insert(key) } else { chosenKeys.remove(key) }
            }
        )
    }

    private func chooseFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.message = "Choose a KeyVault archive (.lokalite)."
        if panel.runModal() == .OK { fileURL = panel.url }
    }

    private func preview() {
        failure = nil
        guard let fileURL else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            guard VaultArchive.isArchive(data) else {
                failure = "This is not a full-vault archive. Single-project backups are restored with `lokalite restore`."
                return
            }
            let opened = try VaultArchive.open(data, passphrase: passphrase)
            guard let computed = vault.planArchiveImport(opened) else { return }
            payload = opened
            plan = computed
            passphrase = ""
        } catch let error as ArchiveError {
            failure = error.localizedDescription
        } catch {
            failure = "Could not read the file."
        }
    }

    private func apply() {
        guard let payload else { return }
        failure = nil
        if let result = vault.restoreArchive(payload, overwriteKeys: overwriteKeys) {
            summary = result
        }
    }
}
