import AppKit
import SwiftUI
import KeyVaultCore
import SymbolPicker

// MARK: - Nouveau secret / import .env

struct NewSecretSheet: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    enum Mode: String, CaseIterable, Identifiable {
        case single = "Un secret"
        case importEnv = "Importer un .env"
        var id: String { rawValue }
    }

    @State private var mode: Mode

    // Un secret
    @State private var name = ""
    @State private var value = ""
    @State private var note = ""
    @State private var showValue = false
    @State private var environment = StandardEnvironment.prod
    @State private var environmentChosen = false

    // Import
    @State private var envText = ""
    @State private var sourceExtension = "txt"
    @State private var sourceName: String?
    @State private var plan: ImportPlan?
    @State private var replaceExisting = false

    init(importMode: Bool) {
        _mode = State(initialValue: importMode ? .importEnv : .single)
    }

    private var pairs: [(name: String, value: String)] {
        EnvFileFormat.parse(content: envText, fileExtension: sourceExtension)
    }

    private var statusByName: [String: ImportStatus] {
        Dictionary(plan?.items.map { ($0.name, $0.status) } ?? [], uniquingKeysWith: { _, last in last })
    }

    private var canSubmit: Bool {
        switch mode {
        case .single: return name.isValidSecretName && !value.isEmpty
        case .importEnv: return !pairs.isEmpty
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ajouter")
                .font(.headline)

            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            switch mode {
            case .single: singleForm
            case .importEnv: importForm
            }

            HStack {
                Text("Les noms contenant sandbox, dev, test, local ou staging vont en Dev.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(submitTitle) { submit() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSubmit)
            }
        }
        .padding(20)
        .frame(width: 480)
    }

    private var submitTitle: String {
        switch mode {
        case .single: return "Ajouter"
        case .importEnv:
            let count = pairs.count
            return count > 1 ? "Importer \(count) secrets" : "Importer"
        }
    }

    // MARK: Un secret

    private var singleForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Nom").font(.caption).foregroundStyle(.secondary)
                TextField("STRIPE_SECRET_KEY", text: $name)
                    .font(.secretName)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                if !name.isEmpty && !name.isValidSecretName {
                    Text("Utilisez des lettres, des chiffres et _, sans commencer par un chiffre.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Valeur").font(.caption).foregroundStyle(.secondary)
                HStack {
                    Group {
                        if showValue {
                            TextField("Valeur", text: $value)
                        } else {
                            SecureField("Valeur", text: $value)
                        }
                    }
                    .font(.secretValue)
                    .textFieldStyle(.roundedBorder)
                    Button {
                        showValue.toggle()
                    } label: {
                        Image(systemName: showValue ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.borderless)
                    .help(showValue ? "Masquer la valeur" : "Afficher la valeur")
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text("Environnement").font(.caption).foregroundStyle(.secondary)
                    if !environmentChosen {
                        Text("· déduit du nom").font(.caption).foregroundStyle(.tertiary)
                    }
                }
                Picker("Environnement", selection: Binding(
                    get: { environment },
                    set: { environment = $0; environmentChosen = true }
                )) {
                    ForEach(StandardEnvironment.all, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 160)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Note (facultatif)").font(.caption).foregroundStyle(.secondary)
                TextField("Où l'utiliser, quand la renouveler…", text: $note, axis: .vertical)
                    .lineLimit(2...3)
                    .textFieldStyle(.roundedBorder)
            }
        }
        .onChange(of: name) { _, newName in
            if !environmentChosen { environment = StandardEnvironment.guess(forSecretNamed: newName) }
        }
    }

    // MARK: Import

    private var importForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Collez le contenu d'un fichier .env ou choisissez un fichier.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Choisir un fichier…") { chooseFile() }
            }
            TextEditor(text: $envText)
                .font(.secretValue)
                .frame(height: 96)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
            if let sourceName {
                Text(sourceName).font(.caption).foregroundStyle(.secondary)
            }

            if pairs.isEmpty {
                Text("Aucun secret détecté pour l'instant.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else {
                let devCount = pairs.filter { StandardEnvironment.guess(forSecretNamed: $0.name) == StandardEnvironment.dev }.count
                Text("\(pairs.count) secret\(pairs.count > 1 ? "s" : "") · \(devCount) en Dev · \(pairs.count - devCount) en Prod")
                    .font(.subheadline)
                List {
                    ForEach(Array(pairs.enumerated()), id: \.offset) { _, pair in
                        HStack {
                            Text(pair.name).font(.secretName).lineLimit(1)
                            Spacer()
                            statusLabel(statusByName[pair.name])
                            EnvironmentPill(name: StandardEnvironment.guess(forSecretNamed: pair.name))
                        }
                    }
                }
                .frame(height: 170)
                if let plan, plan.conflictCount > 0 {
                    Toggle("Remplacer les \(plan.conflictCount) valeur\(plan.conflictCount > 1 ? "s" : "") différente\(plan.conflictCount > 1 ? "s" : "")",
                           isOn: $replaceExisting)
                }
            }
        }
        .onChange(of: envText) { _, _ in refreshPlan() }
        .onChange(of: sourceExtension) { _, _ in refreshPlan() }
    }

    @ViewBuilder
    private func statusLabel(_ status: ImportStatus?) -> some View {
        switch status {
        case .new: Text("Nouveau").font(.caption).foregroundStyle(Color.brand)
        case .unchanged: Text("Identique").font(.caption).foregroundStyle(.secondary)
        case .conflict: Text("Différent").font(.caption).foregroundStyle(.orange)
        case nil: EmptyView()
        }
    }

    // MARK: Actions

    private func refreshPlan() {
        replaceExisting = false
        guard let project = vault.selectedProject, !pairs.isEmpty else {
            plan = nil
            return
        }
        plan = vault.planEnvImport(pairs: pairs, projectId: project.id)
    }

    private func chooseFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.showsHiddenFiles = true
        panel.message = "Choisissez un fichier .env, .txt ou .md."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            vault.errorMessage = "Impossible de lire ce fichier."
            return
        }
        sourceExtension = url.pathExtension
        sourceName = url.lastPathComponent
        envText = content
    }

    private func submit() {
        switch mode {
        case .single:
            let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
            let added = vault.add(name: name, value: value,
                                  description: trimmedNote.isEmpty ? nil : trimmedNote,
                                  environmentName: environment)
            guard added else { return }
            // Affiche l'environnement où le secret vient d'être rangé.
            if vault.selectedEnvironment?.name != environment,
               let target = vault.environments.first(where: { $0.name == environment }) {
                vault.makeEnvironmentActive(target)
            }
            dismiss()
        case .importEnv:
            guard let project = vault.selectedProject else { return }
            let overwriteNames: Set<String> = replaceExisting ? Set(plan?.conflicts.map(\.name) ?? []) : []
            if vault.importEnv(pairs: pairs, projectId: project.id, overwriteNames: overwriteNames) != nil {
                dismiss()
            }
        }
    }
}

// MARK: - Modifier un secret

struct EditSecretSheet: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    let secret: Secret
    @State private var value: String
    @State private var note: String
    @State private var showValue = false

    init(secret: Secret) {
        self.secret = secret
        _value = State(initialValue: secret.value)
        _note = State(initialValue: secret.description ?? "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Modifier le secret")
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("Nom").font(.caption).foregroundStyle(.secondary)
                Text(secret.name).font(.secretName).textSelection(.enabled)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Valeur").font(.caption).foregroundStyle(.secondary)
                HStack {
                    Group {
                        if showValue {
                            TextField("Valeur", text: $value)
                        } else {
                            SecureField("Valeur", text: $value)
                        }
                    }
                    .font(.secretValue)
                    .textFieldStyle(.roundedBorder)
                    Button {
                        showValue.toggle()
                    } label: {
                        Image(systemName: showValue ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.borderless)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Note").font(.caption).foregroundStyle(.secondary)
                TextField("Facultatif", text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Enregistrer") {
                    vault.update(name: secret.name, value: value, description: note)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(value.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 440)
    }
}

// MARK: - Projet

struct ProjectSheet: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    let project: Project?
    @State private var name: String
    @State private var icon: String?
    @State private var pickingIcon = false

    init(project: Project?) {
        self.project = project
        _name = State(initialValue: project?.name ?? "")
        _icon = State(initialValue: project?.icon ?? "folder")
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(project == nil ? "Nouveau projet" : "Modifier le projet")
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                Text("Nom").font(.caption).foregroundStyle(.secondary)
                TextField("Mon projet", text: $name)
                    .textFieldStyle(.roundedBorder)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Icône").font(.caption).foregroundStyle(.secondary)
                Button {
                    pickingIcon = true
                } label: {
                    Image(systemName: icon ?? "folder")
                        .frame(width: 28)
                }
            }

            HStack {
                Spacer()
                Button("Annuler", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(project == nil ? "Créer" : "Enregistrer") { save() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .disabled(trimmedName.isEmpty)
            }
        }
        .padding(20)
        .frame(width: 380)
        .sheet(isPresented: $pickingIcon) {
            SymbolPicker(symbol: $icon)
        }
    }

    private func save() {
        guard let project else {
            vault.addProject(name: trimmedName, icon: icon ?? "folder")
            dismiss()
            return
        }
        if (icon ?? "folder") != (project.icon ?? "folder") {
            vault.setProjectIcon(project, icon: icon ?? "folder")
        }
        if trimmedName != project.name,
           let fresh = vault.projects.first(where: { $0.id == project.id }) {
            vault.renameProject(fresh, newName: trimmedName)
        }
        dismiss()
    }
}

// MARK: - Historique

struct ActivitySheet: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()

    var body: some View {
        @Bindable var vault = vault
        VStack(alignment: .leading, spacing: 12) {
            Text("Historique d'activité")
                .font(.headline)

            HStack {
                TextField("Rechercher un secret ou un environnement", text: $vault.activityFilter.search)
                    .textFieldStyle(.roundedBorder)
                Picker("Projet", selection: $vault.activityFilter.projectName) {
                    Text("Tous les projets").tag(String?.none)
                    ForEach(vault.projects) { Text($0.name).tag(String?.some($0.name)) }
                }
                .labelsHidden()
                .frame(width: 160)
            }

            if vault.activityEntries.isEmpty {
                ContentUnavailableView("Aucune activité", systemImage: "clock.arrow.circlepath")
                    .frame(height: 240)
            } else {
                List(vault.activityEntries) { entry in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.secretName).font(.secretName).lineLimit(1)
                            Text("\(entry.projectName) · \(entry.environmentName)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(label(for: entry.action))
                            .font(.caption)
                            .foregroundStyle(color(for: entry.action))
                        Text(Self.relativeFormatter.localizedString(for: entry.accessedAt, relativeTo: Date()))
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .frame(width: 90, alignment: .trailing)
                    }
                }
                .frame(height: 300)
            }

            HStack {
                Spacer()
                Button("Terminé") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 560)
        .onAppear { vault.reloadActivity() }
        .onChange(of: vault.activityFilter) { _, _ in vault.reloadActivity() }
    }

    private func label(for action: ActivityLogEntry.Action) -> String {
        switch action {
        case .read: return "copié"
        case .created: return "créé"
        case .updated: return "modifié"
        case .deleted: return "supprimé"
        case .denied: return "refusé"
        }
    }

    private func color(for action: ActivityLogEntry.Action) -> Color {
        switch action {
        case .read: return .secondary
        case .created: return .brand
        case .updated: return .blue
        case .deleted: return .orange
        case .denied: return .red
        }
    }
}
