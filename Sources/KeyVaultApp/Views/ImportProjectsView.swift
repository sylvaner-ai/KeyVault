import AppKit
import SwiftUI
import KeyVaultCore

/// Import de projets depuis des fichiers `.env` : un fichier, un projet. Le nom du fichier
/// donne le nom du projet (modifiable). Un projet qui existe déjà reçoit les nouveaux secrets ;
/// une valeur différente n'est remplacée que si l'on le demande.
struct ImportProjectsView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private struct Entry: Identifiable {
        let id = UUID()
        let file: VaultViewModel.EnvFileContent
        var name: String
        var projectExists = false
        var plan: ImportPlan?

        var conflictNames: Set<String> { Set(plan?.conflicts.map(\.name) ?? []) }
        var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }
        var isImportable: Bool { file.secretCount > 0 && !trimmedName.isEmpty }
    }

    private struct Totals {
        var created = 0
        var updated = 0
        var added = 0
        var replaced = 0
        var kept = 0
    }

    @State private var entries: [Entry] = []
    @State private var replaceExisting = false
    @State private var failure: String?
    @State private var result: Totals?
    @State private var isTargeted = false

    private var importable: [Entry] { entries.filter(\.isImportable) }
    private var conflictCount: Int { importable.reduce(0) { $0 + $1.conflictNames.count } }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Importer des projets").font(.headline)

            if let result {
                resultView(result)
            } else {
                formView
            }
        }
        .padding(20)
        .frame(width: 520)
        .dropDestination(for: URL.self) { urls, _ in
            addFiles(urls)
            return true
        } isTargeted: { isTargeted = $0 }
        .overlay {
            if isTargeted {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.brand, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    .padding(4)
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: Formulaire

    private var formView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button("Choisir des fichiers .env…") { chooseFiles() }
                Text("ou déposez-les ici")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            if entries.isEmpty {
                Text("Chaque fichier devient un projet. « boutique.env » crée le projet « boutique ». Un fichier « .env » prend le nom de son dossier.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
            } else {
                List {
                    ForEach($entries) { $entry in
                        entryRow($entry)
                    }
                }
                .frame(height: min(CGFloat(entries.count) * 78 + 12, 280))

                if conflictCount > 0 {
                    Toggle("Remplacer les \(conflictCount) valeur\(conflictCount > 1 ? "s" : "") différente\(conflictCount > 1 ? "s" : "")",
                           isOn: $replaceExisting)
                }
            }

            Text("Les noms contenant sandbox, dev, test, local, staging, debug ou demo vont en Dev, les autres en Prod, sauf sous un commentaire « # [Dev] » ou « # [Prod] ».")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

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
                Button(importTitle) { runImport() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
                    .disabled(importable.isEmpty)
            }
        }
    }

    private var importTitle: String {
        importable.count > 1 ? "Importer \(importable.count) projets" : "Importer"
    }

    private func entryRow(_ entry: Binding<Entry>) -> some View {
        let value = entry.wrappedValue
        let devCount = value.plan?.items.filter { $0.environment == StandardEnvironment.dev }.count ?? 0
        let total = value.file.secretCount
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                TextField("Nom du projet", text: entry.name)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: entry.wrappedValue.name) { _, _ in refreshPlan(id: value.id) }
                Text(value.projectExists ? "Projet existant" : "Nouveau projet")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(value.projectExists ? Color.secondary : Color.brand)
                Button {
                    entries.removeAll { $0.id == value.id }
                    replaceExisting = replaceExisting && conflictCount > 0
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .help("Retirer ce fichier")
            }
            Text(value.file.url.lastPathComponent)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
            if total == 0 {
                Text("Aucun secret reconnu dans ce fichier.")
                    .font(.caption)
                    .foregroundStyle(.orange)
            } else {
                Text("\(total) secret\(total > 1 ? "s" : "") · \(devCount) en Dev · \(total - devCount) en Prod"
                     + detail(of: value))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func detail(of entry: Entry) -> String {
        var parts: [String] = []
        if let plan = entry.plan, entry.projectExists {
            if plan.unchangedCount > 0 { parts.append("\(plan.unchangedCount) identique\(plan.unchangedCount > 1 ? "s" : "")") }
            if plan.conflictCount > 0 { parts.append("\(plan.conflictCount) différent\(plan.conflictCount > 1 ? "s" : "")") }
        }
        if entry.file.ignoredCount > 0 {
            parts.append("\(entry.file.ignoredCount) ignoré\(entry.file.ignoredCount > 1 ? "s" : "") (nom invalide)")
        }
        return parts.isEmpty ? "" : " · " + parts.joined(separator: " · ")
    }

    // MARK: Résultat

    private func resultView(_ result: Totals) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Import terminé", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("\(result.created) projet\(result.created > 1 ? "s" : "") créé\(result.created > 1 ? "s" : "") · \(result.updated) complété\(result.updated > 1 ? "s" : "")")
                .font(.subheadline)
            Text("\(result.added) ajouté\(result.added > 1 ? "s" : "") · \(result.replaced) remplacé\(result.replaced > 1 ? "s" : "") · \(result.kept) conservé\(result.kept > 1 ? "s" : "")")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Terminé") { dismiss() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(BrandButtonStyle())
            }
        }
    }

    // MARK: Actions

    private func chooseFiles() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.showsHiddenFiles = true
        panel.message = "Choisissez un ou plusieurs fichiers .env : un fichier par projet."
        guard panel.runModal() == .OK else { return }
        addFiles(panel.urls)
    }

    private func addFiles(_ urls: [URL]) {
        failure = nil
        var unreadable: [String] = []
        for url in urls {
            guard let file = VaultViewModel.EnvFileContent.read(url) else {
                unreadable.append(url.lastPathComponent)
                continue
            }
            var entry = Entry(file: file, name: EnvFileFormat.projectName(forFileAt: url))
            apply(plan: vault.planEnvProjectImport(name: entry.trimmedName, file: file), to: &entry)
            entries.append(entry)
        }
        if !unreadable.isEmpty {
            failure = "Fichier illisible (texte UTF-8 attendu) : \(unreadable.joined(separator: ", "))."
        }
    }

    private func refreshPlan(id: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        var entry = entries[index]
        let name = entry.trimmedName
        if name.isEmpty {
            entry.projectExists = false
            entry.plan = nil
        } else {
            apply(plan: vault.planEnvProjectImport(name: name, file: entry.file), to: &entry)
        }
        entries[index] = entry
        if conflictCount == 0 { replaceExisting = false }
    }

    private func apply(plan: (projectExists: Bool, plan: ImportPlan)?, to entry: inout Entry) {
        entry.projectExists = plan?.projectExists ?? false
        entry.plan = plan?.plan
    }

    private func runImport() {
        failure = nil
        var total = Totals()
        var lastProject: Project?
        for entry in importable {
            let overwrite = replaceExisting ? entry.conflictNames : []
            guard let outcome = vault.importEnvProject(name: entry.trimmedName, file: entry.file,
                                                       overwriteNames: overwrite) else {
                // Le message d'erreur est déjà affiché par la fenêtre principale.
                return
            }
            if outcome.created { total.created += 1 } else { total.updated += 1 }
            total.added += outcome.summary.added
            total.replaced += outcome.summary.updated
            total.kept += outcome.summary.skipped
            lastProject = outcome.project
        }
        if let lastProject { vault.selectProject(lastProject) }
        result = total
    }
}
