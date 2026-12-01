import AppKit
import SwiftUI
import KeyVaultCore

/// Ce que la fenêtre principale peut présenter en feuille.
enum MainSheet: Identifiable {
    case newSecret(importMode: Bool)
    case newProject
    case editProject(Project)
    case editSecret(Secret)
    case export
    case restore
    case activity

    var id: String {
        switch self {
        case .newSecret(let importMode): return importMode ? "import" : "newSecret"
        case .newProject: return "newProject"
        case .editProject(let project): return "editProject-\(project.id)"
        case .editSecret(let secret): return "editSecret-\(secret.id)"
        case .export: return "export"
        case .restore: return "restore"
        case .activity: return "activity"
        }
    }
}

/// Fenêtre principale : projets à gauche, secrets au centre, détail du secret à droite.
struct MainWindow: View {
    @Environment(VaultViewModel.self) private var vault
    @State private var sheet: MainSheet?
    @State private var projectToDelete: Project?

    var body: some View {
        Group {
            if vault.isLocked {
                LockedView()
            } else {
                NavigationSplitView {
                    ProjectSidebar(sheet: $sheet, projectToDelete: $projectToDelete)
                        .navigationSplitViewColumnWidth(min: 190, ideal: 220, max: 280)
                } detail: {
                    if vault.selectedProject != nil {
                        SecretsPane(sheet: $sheet)
                    } else {
                        ContentUnavailableView {
                            Label("Aucun projet", systemImage: "folder.badge.plus")
                        } description: {
                            Text("Créez un projet pour y ranger vos secrets.")
                        } actions: {
                            Button("Nouveau projet") { sheet = .newProject }
                                .buttonStyle(.borderedProminent)
                        }
                    }
                }
            }
        }
        .tint(.brand)
        .frame(minWidth: 980, minHeight: 540)
        .preferredColorScheme(vault.colorScheme)
        .onAppear {
            if vault.isLocked { vault.unlock() }
            consumePendingAddSecret()
        }
        .onChange(of: vault.pendingAddSecret) { _, _ in consumePendingAddSecret() }
        .onChange(of: vault.isLocked) { _, locked in
            if locked {
                sheet = nil
                projectToDelete = nil
            }
        }
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet)
                .environment(vault)
                .tint(.brand)
        }
        .confirmationDialog(
            "Supprimer le projet « \(projectToDelete?.name ?? "") » ?",
            isPresented: Binding(
                get: { projectToDelete != nil },
                set: { if !$0 { projectToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: projectToDelete
        ) { project in
            Button("Supprimer le projet et ses secrets", role: .destructive) {
                vault.deleteProject(project, includingContents: true)
            }
            Button("Annuler", role: .cancel) {}
        } message: { _ in
            Text("Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
        }
        .alert(
            "Une erreur est survenue",
            isPresented: Binding(
                get: { vault.errorMessage != nil },
                set: { if !$0 { vault.errorMessage = nil } }
            )
        ) {
            Button("OK") { vault.errorMessage = nil }
        } message: {
            Text(vault.errorMessage ?? "")
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: MainSheet) -> some View {
        switch sheet {
        case .newSecret(let importMode): NewSecretSheet(importMode: importMode)
        case .newProject: ProjectSheet(project: nil)
        case .editProject(let project): ProjectSheet(project: project)
        case .editSecret(let secret): EditSecretSheet(secret: secret)
        case .export: ExportView()
        case .restore: RestoreView()
        case .activity: ActivitySheet()
        }
    }

    /// Le popover demande l'ajout d'un secret : la fenêtre s'en charge, car un popover
    /// de barre des menus se ferme dès qu'une feuille prend le focus.
    private func consumePendingAddSecret() {
        guard vault.pendingAddSecret, !vault.isLocked else { return }
        vault.pendingAddSecret = false
        sheet = .newSecret(importMode: false)
    }
}

// MARK: - Verrouillé

struct LockedView: View {
    @Environment(VaultViewModel.self) private var vault

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("KeyVault est verrouillé")
                .font(.title2.weight(.semibold))
            Text("Déverrouillez avec Touch ID ou le mot de passe de votre session.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Déverrouiller") { vault.unlock() }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Barre latérale

struct ProjectSidebar: View {
    @Environment(VaultViewModel.self) private var vault
    @Binding var sheet: MainSheet?
    @Binding var projectToDelete: Project?

    var body: some View {
        List(selection: Binding<Project.ID?>(
            get: { vault.selectedProject?.id },
            set: { id in
                if let project = vault.projects.first(where: { $0.id == id }) {
                    vault.selectProject(project)
                }
            }
        )) {
            Section("Projets") {
                ForEach(vault.projects) { project in
                    Label(project.name, systemImage: project.icon ?? "folder")
                        .tag(project.id)
                        .contextMenu {
                            Button("Modifier le projet…") { sheet = .editProject(project) }
                            Divider()
                            Button("Supprimer le projet…", role: .destructive) {
                                projectToDelete = project
                            }
                        }
                }
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            Button {
                sheet = .newProject
            } label: {
                Label("Nouveau projet", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.borderless)
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }
}

// MARK: - Liste des secrets

struct SecretsPane: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.openSettings) private var openSettings
    @Binding var sheet: MainSheet?

    @State private var query = ""
    @State private var selection: Secret.ID?
    @State private var revealed: Set<Secret.ID> = []
    @State private var secretToDelete: Secret?
    @State private var toast: String?

    private var filtered: [Secret] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return vault.secrets }
        return vault.secrets.filter {
            $0.name.lowercased().contains(q) || ($0.description?.lowercased().contains(q) ?? false)
        }
    }

    private var selectedSecret: Secret? {
        vault.secrets.first { $0.id == selection }
    }

    private var subtitle: String {
        let count = vault.secrets.count
        return "\(count) secret\(count > 1 ? "s" : "")"
    }

    var body: some View {
        content
            .navigationTitle(vault.selectedProject?.name ?? "KeyVault")
            .navigationSubtitle(subtitle)
            .searchable(text: $query, placement: .toolbar, prompt: "Rechercher")
            .toolbar { toolbarContent }
            .inspector(isPresented: Binding(
                get: { selectedSecret != nil },
                set: { if !$0 { selection = nil } }
            )) {
                if let secret = selectedSecret {
                    SecretInspector(
                        secret: secret,
                        revealed: $revealed,
                        onCopy: { copy(secret, $0) },
                        onEdit: { sheet = .editSecret(secret) },
                        onDelete: { secretToDelete = secret },
                        onMoved: { selection = nil }
                    )
                    .inspectorColumnWidth(min: 260, ideal: 300, max: 380)
                }
            }
            .overlay(alignment: .bottom) {
                if let toast { CopiedToast(message: toast) }
            }
            .animation(.easeInOut(duration: 0.2), value: toast)
            .onChange(of: vault.selectedProject?.id) { _, _ in
                selection = nil
                revealed = []
                query = ""
            }
            .onChange(of: vault.selectedEnvironment?.id) { _, _ in selection = nil }
            .confirmationDialog(
                "Supprimer « \(secretToDelete?.name ?? "") » ?",
                isPresented: Binding(
                    get: { secretToDelete != nil },
                    set: { if !$0 { secretToDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: secretToDelete
            ) { secret in
                Button("Supprimer le secret", role: .destructive) {
                    vault.delete(secret)
                    selection = nil
                }
                Button("Annuler", role: .cancel) {}
            } message: { _ in
                Text("Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
            }
    }

    // MARK: Contenu

    @ViewBuilder
    private var content: some View {
        if vault.secrets.isEmpty {
            ContentUnavailableView {
                Label("Aucun secret en \(vault.selectedEnvironment?.name ?? StandardEnvironment.prod)",
                      systemImage: "key")
            } description: {
                Text("Ajoutez une clé, ou importez un fichier .env.")
            } actions: {
                Button("Nouveau secret") { sheet = .newSecret(importMode: false) }
                    .buttonStyle(.borderedProminent)
                Button("Importer un .env…") { sheet = .newSecret(importMode: true) }
            }
        } else if filtered.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            table
        }
    }

    private var table: some View {
        Table(filtered, selection: $selection) {
            TableColumn("Nom") { secret in
                Text(secret.name)
                    .font(.secretName)
                    .lineLimit(1)
            }
            TableColumn("Valeur") { secret in
                Text(revealed.contains(secret.id) ? secret.value : Mask.text)
                    .font(.secretValue)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            TableColumn("") { secret in
                HStack(spacing: 6) {
                    Button {
                        toggleReveal(secret)
                    } label: {
                        Image(systemName: revealed.contains(secret.id) ? "eye.slash" : "eye")
                    }
                    .help(revealed.contains(secret.id) ? "Masquer la valeur" : "Afficher la valeur")
                    Button {
                        copy(secret, .value)
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }
                    .help("Copier la valeur")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
            }
            .width(min: 64, ideal: 64, max: 64)
        }
        .contextMenu(forSelectionType: Secret.ID.self) { ids in
            if let secret = secret(for: ids) {
                Button("Copier la valeur") { copy(secret, .value) }
                Button("Copier NOM=valeur") { copy(secret, .dotenvLine) }
                Button("Modifier…") { sheet = .editSecret(secret) }
                Divider()
                Button("Supprimer…", role: .destructive) { secretToDelete = secret }
            }
        } primaryAction: { ids in
            if let secret = secret(for: ids) { copy(secret, .value) }
        }
        .onKeyPress(.return) {
            guard let secret = selectedSecret else { return .ignored }
            copy(secret, .value)
            return .handled
        }
        .onKeyPress(.space) {
            guard let secret = selectedSecret else { return .ignored }
            toggleReveal(secret)
            return .handled
        }
        .onDeleteCommand {
            if let secret = selectedSecret { secretToDelete = secret }
        }
    }

    // MARK: Barre d'outils

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Picker("Environnement", selection: Binding(
                get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
                set: { name in
                    if let env = vault.environments.first(where: { $0.name == name }) {
                        vault.makeEnvironmentActive(env)
                    }
                }
            )) {
                ForEach(vault.environments) { env in
                    Text(env.name).tag(env.name)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 120)
            .help("Environnement affiché")
        }
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Button("Importer un fichier .env…") { sheet = .newSecret(importMode: true) }
                Button("Exporter…") { sheet = .export }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                Button("Restaurer une archive…") { sheet = .restore }
                Divider()
                Button("Copier tout en .env") {
                    vault.copyEnvFile()
                    flash("Copié · effacé du presse-papiers dans \(Int(vault.clipboardClearSeconds)) s")
                }
                Button("Historique d'activité…") { sheet = .activity }
                Divider()
                Button("Réglages…") {
                    NSApp.activate(ignoringOtherApps: true)
                    openSettings()
                }
            } label: {
                Label("Plus d'actions", systemImage: "ellipsis.circle")
            }
            .help("Importer, exporter, historique, réglages")
        }
        ToolbarItem(placement: .primaryAction) {
            Button {
                vault.lock()
            } label: {
                Label("Verrouiller", systemImage: "lock")
            }
            .keyboardShortcut("l", modifiers: .command)
            .help("Verrouiller (⌘L)")
        }
        ToolbarItem(placement: .primaryAction) {
            Button {
                sheet = .newSecret(importMode: false)
            } label: {
                Label("Nouveau secret", systemImage: "plus")
                    .labelStyle(.titleAndIcon)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("n", modifiers: .command)
            .help("Nouveau secret (⌘N)")
        }
    }

    // MARK: Actions

    private func secret(for ids: Set<Secret.ID>) -> Secret? {
        guard let id = ids.first else { return nil }
        return vault.secrets.first { $0.id == id }
    }

    private func toggleReveal(_ secret: Secret) {
        if revealed.contains(secret.id) {
            revealed.remove(secret.id)
        } else {
            revealed.insert(secret.id)
        }
    }

    private func copy(_ secret: Secret, _ format: VaultViewModel.CopyFormat) {
        vault.copyToClipboard(secret, format: format)
        flash("Copié · effacé du presse-papiers dans \(Int(vault.clipboardClearSeconds)) s")
    }

    private func flash(_ message: String) {
        toast = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.8))
            if toast == message { toast = nil }
        }
    }
}

// MARK: - Détail d'un secret

struct SecretInspector: View {
    @Environment(VaultViewModel.self) private var vault
    let secret: Secret
    @Binding var revealed: Set<Secret.ID>
    let onCopy: (VaultViewModel.CopyFormat) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoved: () -> Void

    private var isRevealed: Bool { revealed.contains(secret.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(secret.name)
                .font(.system(.headline, design: .monospaced))
                .textSelection(.enabled)
                .lineLimit(2)

            field("Valeur") {
                HStack(alignment: .top, spacing: 6) {
                    Text(isRevealed ? secret.value : Mask.text)
                        .font(.secretValue)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button {
                        if isRevealed { revealed.remove(secret.id) } else { revealed.insert(secret.id) }
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.borderless)
                    .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur")
                }
                .padding(8)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 7))
            }

            field("Environnement") {
                Picker("Environnement", selection: Binding(
                    get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
                    set: { name in
                        guard name != vault.selectedEnvironment?.name else { return }
                        vault.moveSecret(secret, toEnvironmentName: name)
                        onMoved()
                    }
                )) {
                    ForEach(StandardEnvironment.all, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            field("Note") {
                Text(secret.description?.isEmpty == false ? secret.description! : "Aucune note")
                    .foregroundStyle(secret.description?.isEmpty == false ? .primary : .secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 8)

            VStack(spacing: 8) {
                actionButton("Copier la valeur", systemImage: "doc.on.doc", prominent: true) { onCopy(.value) }
                actionButton("Copier NOM=valeur", systemImage: "text.alignleft") { onCopy(.dotenvLine) }
                actionButton("Modifier…", systemImage: "pencil") { onEdit() }
                Divider().padding(.vertical, 2)
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Supprimer le secret", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }

    @ViewBuilder
    private func actionButton(
        _ title: String, systemImage: String, prominent: Bool = false, action: @escaping () -> Void
    ) -> some View {
        if prominent {
            Button(action: action) {
                Label(title, systemImage: systemImage).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        } else {
            Button(action: action) {
                Label(title, systemImage: systemImage).frame(maxWidth: .infinity)
            }
            .controlSize(.large)
        }
    }
}
