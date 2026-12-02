import AppKit
import SwiftUI
import KeyVaultCore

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
    @State private var isWorking = false
    @State private var summary: ArchiveImportSummary?

    private var isTextFile: Bool { fileURL?.pathExtension.lowercased() == "txt" }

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
            Text(preloaded == nil ? "Restaurer ou importer des projets" : "Restaurer une sauvegarde automatique").font(.headline)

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
            "Remplacer \(overwriteKeys.count) valeur\(overwriteKeys.count > 1 ? "s" : "") existante\(overwriteKeys.count > 1 ? "s" : "") ?",
            isPresented: $confirmOverwrite,
            titleVisibility: .visible
        ) {
            Button("Remplacer et restaurer", role: .destructive) { apply() }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Leurs valeurs actuelles seront remplacées.")
        }
    }

    // MARK: Step 1 — open

    private var openView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button("Choisir un fichier…") { chooseFile() }
                Text(fileURL?.lastPathComponent ?? "Aucun fichier choisi")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            if !isTextFile {
                SecureField("Mot de passe de l'archive", text: $passphrase)
            }
            Text(isTextFile
                 ? "Fichier .txt exporté par KeyVault (tous les projets). Un aperçu s'affiche avant toute modification."
                 : "L'archive est déchiffrée en mémoire seulement. Un aperçu s'affiche avant toute modification.")
                .font(.caption)
                .foregroundStyle(.secondary)
            errorText
            HStack {
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(isWorking ? "Calcul…" : "Aperçu") { preview() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
                    .disabled(fileURL == nil || (!isTextFile && passphrase.isEmpty) || isWorking)
            }
        }
    }

    // MARK: Step 2 — preview

    private func previewView(plan: ImportPlan, payload: VaultArchivePayload) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(payload.projectCount) projets · \(payload.environmentCount) environnements · \(payload.secretCount) secrets")
                .font(.subheadline)
            Text("\(plan.newCount) nouveaux · \(plan.unchangedCount) identiques · \(plan.conflictCount) avec une valeur différente")
                .font(.caption)
                .foregroundStyle(.secondary)

            if plan.conflictCount > 0 {
                Picker("Doublons", selection: $strategy) {
                    Text("Ignorer").tag(DuplicateStrategy.ignore)
                    Text("Remplacer").tag(DuplicateStrategy.overwrite)
                    Text("Choisir").tag(DuplicateStrategy.choose)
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
                            Toggle("Remplacer", isOn: binding(for: item.key))
                                .toggleStyle(.checkbox)
                        } else {
                            Text(strategy == .overwrite ? "Sera remplacé" : "Conservé")
                                .font(.caption)
                                .foregroundStyle(strategy == .overwrite ? .orange : .secondary)
                        }
                    }
                }
                .frame(height: 180)
            } else {
                Text("Aucune valeur existante ne sera remplacée.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            errorText
            HStack {
                if preloaded == nil {
                    Button("Retour") {
                        self.payload = nil
                        self.plan = nil
                        chosenKeys = []
                        strategy = .ignore
                    }
                }
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Restaurer") {
                    if overwriteKeys.isEmpty { apply() } else { confirmOverwrite = true }
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(BrandButtonStyle())
                .disabled(plan.items.isEmpty)
            }
        }
    }

    // MARK: Step 3 — result

    private func resultView(_ summary: ArchiveImportSummary) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Restauration terminée", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("\(summary.added) ajoutés · \(summary.updated) remplacés · \(summary.skipped) conservés")
                .font(.subheadline)
            if summary.projectsCreated > 0 || summary.environmentsCreated > 0 {
                Text("\(summary.projectsCreated) projets et \(summary.environmentsCreated) environnements créés")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !summary.failedNames.isEmpty {
                Text("Non importés (nom invalide) : \(summary.failedNames.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button("Terminé") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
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
        panel.message = "Choisissez une archive KeyVault (.keyvault) ou un fichier .txt de projets."
        if panel.runModal() == .OK { fileURL = panel.url }
    }

    private func preview() {
        failure = nil
        guard let fileURL, !isWorking else { return }
        let secret = passphrase
        if isTextFile {
            do {
                let text = try String(contentsOf: fileURL, encoding: .utf8)
                let parsed = EnvFileFormat.parseVault(text)
                guard parsed.secretCount > 0 else {
                    failure = "Aucun projet reconnu. Chaque projet doit commencer par une ligne « # === Nom du projet === », puis « # [Dev] » ou « # [Prod] »."
                    return
                }
                guard let computed = vault.planArchiveImport(parsed) else { return }
                payload = parsed
                plan = computed
            } catch {
                failure = "Impossible de lire ce fichier (texte UTF-8 attendu)."
            }
            return
        }
        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                let data = try Data(contentsOf: fileURL)
                guard VaultArchive.isArchive(data) else {
                    failure = "Ce fichier n'est pas une archive de coffre complète."
                    return
                }
                // Argon2 est lent : le calcul se fait hors du fil principal.
                let opened = try await Task.detached(priority: .userInitiated) {
                    try VaultArchive.open(data, passphrase: secret)
                }.value
                guard let computed = vault.planArchiveImport(opened) else { return }
                payload = opened
                plan = computed
                passphrase = ""
            } catch let error as ArchiveError {
                failure = error.localizedDescription
            } catch {
                failure = "Impossible de lire ce fichier."
            }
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
