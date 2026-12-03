import AppKit
import SwiftUI
import KeyVaultCore
import SymbolPicker

/// Ce que la fenêtre principale peut présenter en feuille.
enum MainSheet: Identifiable {
    case newSecret(importMode: Bool)
    case newProject
    case export
    case importProjects

    var id: String {
        switch self {
        case .newSecret(let importMode): return importMode ? "import" : "newSecret"
        case .newProject: return "newProject"
        case .export: return "export"
        case .importProjects: return "importProjects"
        }
    }
}

/// Fichiers .env déposés sur un projet, en attente d'une décision : des valeurs existantes diffèrent.
private struct PendingDrop: Identifiable {
    let id = UUID()
    let project: Project
    let files: [VaultViewModel.EnvFileContent]
    let conflictNames: Set<String>
}

/// Fenêtre principale : projets à gauche, secrets au centre, détail du secret à droite.
struct MainWindow: View {
    @Environment(VaultViewModel.self) private var vault
    @State private var sheet: MainSheet?
    @State private var query = ""
    @State private var hits: [SecretSearchHit] = []
    /// Secret à sélectionner dans le projet qu'un résultat de recherche vient d'ouvrir.
    @State private var pendingSecret: SecretSummary.ID?
    /// Fichiers .env déposés sur un projet dont certaines valeurs existent déjà.
    @State private var pendingDrop: PendingDrop?
    @State private var toast: String?
    @State private var paneIsDropTarget = false

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        Group {
            if vault.isLocked {
                LockedView()
            } else {
                HStack(spacing: 0) {
                    ProjectSidebar(sheet: $sheet, query: $query, onDropFiles: dropFiles) {
                        if let first = hits.first { open(first) }
                    }
                    .frame(width: 220)
                    Divider()
                    if isSearching {
                        SearchResultsView(query: query, hits: hits, onOpen: open, onClear: { query = "" })
                    } else if let project = vault.selectedProject {
                        SecretsPane(sheet: $sheet, pendingSecret: $pendingSecret)
                            .dropDestination(for: URL.self) { urls, _ in
                                dropFiles(urls, onto: project)
                            } isTargeted: { paneIsDropTarget = $0 }
                            .overlay {
                                if paneIsDropTarget {
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.brand, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                                        .padding(6)
                                        .allowsHitTesting(false)
                                }
                            }
                    } else {
                        ContentUnavailableView {
                            Label("Aucun projet", systemImage: "folder.badge.plus")
                        } description: {
                            Text("Créez un projet pour y ranger vos secrets.")
                        } actions: {
                            Button("Nouveau projet") { sheet = .newProject }
                                .buttonStyle(BrandButtonStyle())
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.canvasWash.ignoresSafeArea())
                    }
                }
            }
        }
        .ignoresSafeArea(.container, edges: .top)
        .tint(.brand)
        .frame(minWidth: 900, minHeight: 540)
        .preferredColorScheme(vault.colorScheme)
        .onAppear {
            if vault.isLocked { vault.unlock() }
            consumePendingAddSecret()
        }
        .onChange(of: vault.pendingAddSecret) { _, _ in consumePendingAddSecret() }
        .onChange(of: query) { _, newValue in
            hits = newValue.trimmingCharacters(in: .whitespaces).isEmpty ? [] : vault.searchAllProjects(newValue)
        }
        .onChange(of: vault.isLocked) { _, locked in
            if locked {
                sheet = nil
                query = ""
                pendingDrop = nil
            }
        }
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet)
                .environment(vault)
                .tint(.brand)
        }
        .overlay(alignment: .bottom) {
            ZStack {
                if let toast { CopiedToast(message: toast) }
            }
            .animation(.easeInOut(duration: 0.2), value: toast)
        }
        .confirmationDialog(
            "Remplacer \(pendingDrop?.conflictNames.count ?? 0) valeur\((pendingDrop?.conflictNames.count ?? 0) > 1 ? "s" : "") existante\((pendingDrop?.conflictNames.count ?? 0) > 1 ? "s" : "") ?",
            isPresented: Binding(
                get: { pendingDrop != nil },
                set: { if !$0 { pendingDrop = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingDrop
        ) { drop in
            Button("Remplacer les valeurs", role: .destructive) {
                finishDrop(drop, overwrite: drop.conflictNames)
            }
            Button("Conserver les valeurs existantes") {
                finishDrop(drop, overwrite: [])
            }
            Button("Annuler", role: .cancel) {}
        } message: { drop in
            Text("Le projet « \(drop.project.name) » contient déjà ces noms avec une autre valeur. Les nouveaux secrets sont ajoutés dans tous les cas.")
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
        case .newProject: ProjectSheet()
        case .export: ExportView()
        case .importProjects: ImportProjectsView()
        }
    }

    // MARK: Glisser-déposer

    /// Des fichiers .env déposés sur un projet : leurs secrets y sont importés.
    /// Si des valeurs existantes diffèrent, on demande avant de les remplacer.
    private func dropFiles(_ urls: [URL], onto project: Project) -> Bool {
        let files = urls.compactMap { VaultViewModel.EnvFileContent.read($0) }
        guard !files.isEmpty else {
            vault.errorMessage = "Impossible de lire ce fichier (texte UTF-8 attendu)."
            return false
        }
        guard files.contains(where: { $0.secretCount > 0 }) else {
            vault.errorMessage = "Aucun secret reconnu dans ce fichier."
            return false
        }
        var conflicts: Set<String> = []
        for file in files {
            if let result = vault.planEnvProjectImport(name: project.name, file: file) {
                conflicts.formUnion(result.plan.conflicts.map(\.name))
            }
        }
        let drop = PendingDrop(project: project, files: files, conflictNames: conflicts)
        if conflicts.isEmpty {
            finishDrop(drop, overwrite: [])
        } else {
            pendingDrop = drop
        }
        return true
    }

    private func finishDrop(_ drop: PendingDrop, overwrite: Set<String>) {
        var added = 0, replaced = 0, kept = 0
        for file in drop.files {
            guard let outcome = vault.importEnvProject(name: drop.project.name, file: file,
                                                       overwriteNames: overwrite) else { return }
            added += outcome.summary.added
            replaced += outcome.summary.updated
            kept += outcome.summary.skipped
        }
        vault.selectProject(drop.project)
        var message = "« \(drop.project.name) » : \(added) ajouté\(added > 1 ? "s" : "")"
        if replaced > 0 { message += " · \(replaced) remplacé\(replaced > 1 ? "s" : "")" }
        if kept > 0 { message += " · \(kept) déjà présent\(kept > 1 ? "s" : "")" }
        toast = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.5))
            if toast == message { toast = nil }
        }
    }

    /// Ouvre un résultat de recherche : son projet, son environnement, puis le secret lui-même.
    private func open(_ hit: SecretSearchHit) {
        vault.open(hit)
        pendingSecret = hit.secretId
        query = ""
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
                .buttonStyle(BrandButtonStyle())
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Barre latérale

struct ProjectSidebar: View {
    /// Même hauteur que le pied de la liste : les deux filets du bas sont alignés.
    static let footerHeight: CGFloat = 38

    @Environment(VaultViewModel.self) private var vault
    @Binding var sheet: MainSheet?
    /// Recherche dans tous les projets.
    @Binding var query: String
    /// Des fichiers déposés sur un projet. Renvoie `true` si le dépôt est accepté.
    let onDropFiles: ([URL], Project) -> Bool
    let onSubmitSearch: () -> Void

    @FocusState private var searchFocused: Bool
    @State private var confirmDeleteProjects = false

    private var targets: [Project] { vault.targetProjects }

    var body: some View {
        VStack(spacing: 0) {
            searchField
                .padding(.horizontal, 10)
                .padding(.top, 40)
                .padding(.bottom, 10)
            ScrollView {
                VStack(spacing: 2) {
                    ForEach(vault.projects) { project in
                        ProjectRow(
                            project: project,
                            isSelected: vault.projectSelection.contains(project.id),
                            onSelect: { select(project) },
                            onRename: { vault.renameProject(project, newName: $0) },
                            onDropFiles: { onDropFiles($0, project) },
                            onExport: {
                                focus(project)
                                sheet = .export
                            },
                            onDelete: {
                                focus(project)
                                confirmDeleteProjects = true
                            }
                        )
                    }
                }
                .padding(.horizontal, 10)
            }
            Divider()
            actionBar
                .frame(height: Self.footerHeight)
        }
        .background(Color.sidebarWash.ignoresSafeArea())
        .background {
            Button("") { searchFocused = true }
                .keyboardShortcut("f", modifiers: .command)
                .frame(width: 0, height: 0)
                .opacity(0)
                .accessibilityHidden(true)
        }
        .confirmationDialog(
            deleteTitle,
            isPresented: $confirmDeleteProjects,
            titleVisibility: .visible
        ) {
            Button(targets.count > 1 ? "Supprimer les \(targets.count) projets et leurs secrets" : "Supprimer le projet et ses secrets",
                   role: .destructive) {
                vault.deleteProjects(targets)
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Tous les secrets (Dev et Prod) seront supprimés. Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
        }
    }

    // MARK: Actions de la barre

    /// Nouveau, Importer, Exporter, Supprimer : toujours à portée, au pied de la liste.
    /// Exporter et Supprimer visent les projets sélectionnés (⌘-clic, ⇧-clic).
    private var actionBar: some View {
        HStack(spacing: 0) {
            barButton("Nouveau projet", icon: "plus", help: "Nouveau projet (⇧⌘N)") {
                sheet = .newProject
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .foregroundStyle(Color.brand)

            barButton("Importer", icon: "square.and.arrow.down",
                      help: "Importer des projets depuis des fichiers .env (⇧⌘I)") {
                sheet = .importProjects
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])

            barButton("Exporter", icon: "square.and.arrow.up",
                      help: targets.count > 1
                        ? "Exporter les \(targets.count) projets sélectionnés en .env (⇧⌘E)"
                        : "Exporter le projet en .env (⇧⌘E)") {
                sheet = .export
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])
            .disabled(targets.isEmpty)

            barButton("Supprimer", icon: "trash",
                      help: targets.count > 1
                        ? "Supprimer les \(targets.count) projets sélectionnés"
                        : "Supprimer le projet") {
                confirmDeleteProjects = true
            }
            .foregroundStyle(targets.isEmpty ? Color.secondary : Color.red)
            .disabled(targets.isEmpty)
        }
        .padding(.horizontal, 10)
    }

    private func barButton(_ title: String, icon: String, help: String,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .labelStyle(.iconOnly)
                .font(.system(size: 14, weight: .medium))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var deleteTitle: String {
        targets.count == 1
            ? "Supprimer le projet « \(targets[0].name) » ?"
            : "Supprimer \(targets.count) projets ?"
    }

    // MARK: Sélection

    /// Clic : un seul projet. ⌘-clic : ajoute ou retire. ⇧-clic : plage.
    private func select(_ project: Project) {
        query = ""
        let flags = NSEvent.modifierFlags
        if flags.contains(.command) {
            vault.toggleProjectSelection(project)
        } else if flags.contains(.shift) {
            vault.extendProjectSelection(to: project)
        } else {
            vault.selectProject(project)
        }
    }

    /// Un clic droit sur un projet hors sélection le sélectionne avant d'agir.
    private func focus(_ project: Project) {
        if !vault.projectSelection.contains(project.id) { vault.selectProject(project) }
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Rechercher partout", text: $query)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .onSubmit(onSubmitSearch)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .help("Effacer la recherche")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.cardWash, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(searchFocused ? Color.brand : Color.primary.opacity(0.12),
                                                          lineWidth: searchFocused ? 1.5 : 1))
        .help("Cherche un nom de clé ou une note dans tous les projets (⌘F)")
    }
}

/// Une ligne de projet. Un clic la sélectionne, un double clic permet de la renommer sur place.
/// On peut y déposer un fichier .env pour en importer les secrets.
private struct ProjectRow: View {
    let project: Project
    let isSelected: Bool
    let onSelect: () -> Void
    let onRename: (String) -> Void
    let onDropFiles: ([URL]) -> Bool
    let onExport: () -> Void
    let onDelete: () -> Void

    @State private var hovering = false
    @State private var isEditing = false
    @State private var isDropTarget = false
    @State private var draft = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        Group {
            if isEditing {
                rowContent
            } else {
                Button(action: onSelect) { rowContent }
                    .buttonStyle(.plain)
                    .simultaneousGesture(TapGesture(count: 2).onEnded {
                        // ⌘-clic et ⇧-clic servent à sélectionner, pas à renommer.
                        if NSEvent.modifierFlags.intersection([.command, .shift]).isEmpty { startEditing() }
                    })
            }
        }
        .onHover { hovering = $0 }
        .help("Double-cliquez pour renommer · déposez un fichier .env pour importer ses secrets")
        .dropDestination(for: URL.self) { urls, _ in
            onDropFiles(urls)
        } isTargeted: { isDropTarget = $0 }
        .contextMenu {
            Button("Exporter en .env…", action: onExport)
            Divider()
            Button("Supprimer…", role: .destructive, action: onDelete)
        }
    }

    private var rowContent: some View {
        HStack(spacing: 9) {
            Image(systemName: project.icon ?? "folder")
                .foregroundStyle(Color.brand)
                .frame(width: 20)
            if isEditing {
                TextField("Nom du projet", text: $draft)
                    .textFieldStyle(.plain)
                    .focused($fieldFocused)
                    .onSubmit(commit)
                    .onExitCommand(perform: cancel)
                    .onChange(of: fieldFocused) { _, focused in
                        if !focused { commit() }
                    }
            } else {
                Text(project.name)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(background, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            if isDropTarget {
                RoundedRectangle(cornerRadius: 8).stroke(Color.brand, lineWidth: 2)
            }
        }
        .contentShape(Rectangle())
    }

    private func startEditing() {
        onSelect()
        draft = project.name
        isEditing = true
        DispatchQueue.main.async { fieldFocused = true }
    }

    private func commit() {
        guard isEditing else { return }
        isEditing = false
        let name = draft.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty && name != project.name { onRename(name) }
    }

    private func cancel() {
        isEditing = false
    }

    private var background: Color {
        if isDropTarget { return Color.brand.opacity(0.25) }
        if isEditing { return Color.cardWash }
        if isSelected { return Color.brand.opacity(0.18) }
        return hovering ? Color.primary.opacity(0.05) : Color.clear
    }
}

// MARK: - Liste des secrets

struct SecretsPane: View {
    @Environment(VaultViewModel.self) private var vault
    @Binding var sheet: MainSheet?
    /// Secret à sélectionner à l'arrivée (résultat de recherche ouvert depuis la barre latérale).
    @Binding var pendingSecret: SecretSummary.ID?

    /// Secrets sélectionnés (⌘-clic, ⇧-clic, ⇧+flèches).
    @State private var selection: Set<SecretSummary.ID> = []
    /// Début de la plage pour ⇧-clic et ⇧+flèches.
    @State private var anchor: SecretSummary.ID?
    /// Ligne active : celle que les flèches déplacent et que la liste fait défiler.
    @State private var cursor: SecretSummary.ID?
    /// Valeurs affichées, déchiffrées à la demande. Vidées dès qu'une feuille s'ouvre ou que la sélection change.
    @State private var revealed: [SecretSummary.ID: String] = [:]
    @State private var secretsToDelete: [SecretSummary] = []
    @State private var pickingIcon = false
    @State private var toast: String?
    @FocusState private var listFocused: Bool

    private static let nameColumnWidth: CGFloat = 230
    private static let detailWidth: CGFloat = 300

    /// Le secret montré dans la fiche : seulement quand un seul est sélectionné.
    private var selectedSecret: SecretSummary? {
        guard selection.count == 1, let id = selection.first else { return nil }
        return vault.secrets.first { $0.id == id }
    }

    /// Les secrets sélectionnés, dans l'ordre de la liste.
    private var selectedSecrets: [SecretSummary] {
        vault.secrets.filter { selection.contains($0.id) }
    }

    private var subtitle: String {
        let count = vault.secrets.count
        return "\(count) secret\(count > 1 ? "s" : "")"
    }

    // Le panneau de détail est toujours là : l'ouvrir et le fermer ferait bouger toute la zone centrale.
    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                header
                Divider()
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                Divider()
                footer
                    .frame(height: ProjectSidebar.footerHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            detailPanel
                .frame(width: Self.detailWidth)
                .frame(maxHeight: .infinity)
                .background(Color.cardWash)
        }
        .background(Color.canvasWash.ignoresSafeArea())
        .onAppear {
            // Évite qu'un champ de texte prenne le focus tout seul au lancement.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                NSApp.keyWindow?.makeFirstResponder(nil)
            }
        }
        .task(id: pendingSecret) {
            guard let id = pendingSecret else { return }
            // Le changement de projet remet la sélection à zéro : on la pose juste après.
            try? await Task.sleep(for: .milliseconds(120))
            selectOnly(id)
            pendingSecret = nil
        }
        .overlay(alignment: .bottom) {
            ZStack {
                if let toast { CopiedToast(message: toast) }
            }
            .animation(.easeInOut(duration: 0.2), value: toast)
        }
        .onChange(of: vault.selectedProject?.id) { _, _ in
            clearSelection()
            revealed = [:]
        }
        .onChange(of: vault.selectedEnvironment?.id) { _, _ in
            clearSelection()
            revealed = [:]
        }
        .onChange(of: sheet?.id) { _, _ in revealed = [:] }
        .sheet(isPresented: $pickingIcon) {
            SymbolPicker(symbol: Binding<String?>(
                get: { vault.selectedProject?.icon ?? "folder" },
                set: { icon in
                    if let project = vault.selectedProject, let icon { vault.setProjectIcon(project, icon: icon) }
                }
            ))
        }
        .confirmationDialog(
            secretsToDelete.count == 1
                ? "Supprimer « \(secretsToDelete[0].name) » ?"
                : "Supprimer \(secretsToDelete.count) secrets ?",
            isPresented: Binding(
                get: { !secretsToDelete.isEmpty },
                set: { if !$0 { secretsToDelete = [] } }
            ),
            titleVisibility: .visible
        ) {
            Button(secretsToDelete.count > 1 ? "Supprimer les \(secretsToDelete.count) secrets" : "Supprimer le secret",
                   role: .destructive) {
                vault.delete(secretsToDelete)
                clearSelection()
            }
            Button("Annuler", role: .cancel) {}
        } message: {
            Text("Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
        }
    }

    // MARK: En-tête

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: vault.selectedProject?.icon ?? "folder")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.brandGradient, in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) { pickingIcon = true }
                    .help("Double-cliquez pour changer l'icône")
                VStack(alignment: .leading, spacing: 1) {
                    Text(vault.selectedProject?.name ?? "KeyVault")
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                EnvironmentSwitch(selection: environmentBinding)
                    .frame(width: 132)
                    .help("Environnement affiché")
                Button {
                    sheet = .newSecret(importMode: false)
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 14, height: 14)
                }
                .buttonStyle(BrandButtonStyle())
                .keyboardShortcut("n", modifiers: .command)
                .help("Nouveau secret (⌘N)")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
        .padding(.bottom, 14)
        .background {
            // Le cadenas a disparu de l'en-tête ; le raccourci ⌘L reste.
            Button("") { vault.lock() }
                .keyboardShortcut("l", modifiers: .command)
                .frame(width: 0, height: 0)
                .opacity(0)
                .accessibilityHidden(true)
        }
    }

    private var environmentBinding: Binding<String> {
        Binding(
            get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
            set: { name in
                if let env = vault.environments.first(where: { $0.name == name }) {
                    vault.makeEnvironmentActive(env)
                }
            }
        )
    }

    // MARK: Contenu

    @ViewBuilder
    private var content: some View {
        if vault.secrets.isEmpty {
            ContentUnavailableView {
                Label {
                    Text("Aucun secret en \(vault.selectedEnvironment?.name ?? StandardEnvironment.prod)")
                } icon: {
                    Image(systemName: "key").foregroundStyle(Color.brand.opacity(0.6))
                }
            } description: {
                Text("Ajoutez une clé, ou importez un fichier .env.")
            } actions: {
                Button("Importer un .env…") { sheet = .newSecret(importMode: true) }
            }
        } else {
            listView
        }
    }

    @ViewBuilder
    private var footer: some View {
        if vault.secrets.isEmpty {
            Color.clear
        } else {
            HStack(spacing: 8) {
                Text(selection.count > 1
                     ? "\(selection.count) sélectionnés · Suppr : supprimer"
                     : "Entrée : copier · Espace : afficher · Suppr : supprimer · ⌘-clic : multi-sélection")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity)
                Button {
                    vault.copyEnvFile()
                    flash("Copié · effacé du presse-papiers dans \(Int(vault.clipboardClearSeconds)) s")
                } label: {
                    Image(systemName: "doc.on.clipboard")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .help("Copier tout l'environnement affiché au format .env")
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: Liste

    private var listView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text("Nom").frame(width: Self.nameColumnWidth, alignment: .leading)
                Text("Valeur").frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 30)
            .padding(.vertical, 6)
            Divider()
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(vault.secrets) { secret in
                            SecretRow(
                                secret: secret,
                                nameWidth: Self.nameColumnWidth,
                                isSelected: selection.contains(secret.id),
                                showsActions: selection.count == 1 && selection.contains(secret.id),
                                revealedValue: revealed[secret.id],
                                onSelect: { select(secret) },
                                onToggleReveal: { toggleReveal(secret) },
                                onCopy: { copy(secret, $0) },
                                onDelete: { requestDelete(secret) },
                                onRename: { vault.renameSecret(secret, to: $0) }
                            )
                            .id(secret.id)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 6)
                }
                .onChange(of: cursor) { _, id in
                    if let id { proxy.scrollTo(id) }
                }
            }
        }
        .focusable()
        .focused($listFocused)
        .focusEffectDisabled()
        .onKeyPress(keys: [.downArrow]) { press in
            moveSelection(1, extending: press.modifiers.contains(.shift))
            return .handled
        }
        .onKeyPress(keys: [.upArrow]) { press in
            moveSelection(-1, extending: press.modifiers.contains(.shift))
            return .handled
        }
        .onCommand(#selector(NSResponder.selectAll(_:))) {
            selection = Set(vault.secrets.map(\.id))
            anchor = vault.secrets.first?.id
            cursor = vault.secrets.last?.id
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
            let toDelete = selectedSecrets
            if !toDelete.isEmpty { secretsToDelete = toDelete }
        }
    }

    // MARK: Détail

    @ViewBuilder
    private var detailPanel: some View {
        if let secret = selectedSecret {
            SecretInspector(
                secret: secret,
                revealedValue: revealed[secret.id],
                onToggleReveal: { toggleReveal(secret) },
                onCopy: { copy(secret, $0) },
                onSaveValue: { value in
                    if vault.setValue(of: secret, to: value) {
                        revealed[secret.id] = value
                        flash("Valeur enregistrée")
                    }
                },
                onSaveNote: { note in
                    vault.setNote(of: secret, to: note)
                    flash("Note enregistrée")
                },
                onDelete: { secretsToDelete = [secret] },
                onMoved: { clearSelection() }
            )
            .id(secret.id)
        } else if selection.count > 1 {
            multiSelectionPanel
        } else if !vault.secrets.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "key")
                    .font(.system(size: 30))
                    .foregroundStyle(Color.brand.opacity(0.5))
                Text("Sélectionnez un secret")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Color.clear
        }
    }

    // MARK: Plusieurs secrets

    private var multiSelectionPanel: some View {
        VStack(spacing: 14) {
            Image(systemName: "checklist")
                .font(.system(size: 30))
                .foregroundStyle(Color.brand.opacity(0.6))
            Text("\(selection.count) secrets sélectionnés")
                .font(.headline)
            Text("⌘-clic ou ⇧-clic pour ajuster la sélection.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            VStack(spacing: 8) {
                Button {
                    secretsToDelete = selectedSecrets
                } label: {
                    Text("Supprimer les \(selection.count) secrets")
                }
                .buttonStyle(SoftButtonStyle(role: .destructive))
                Button {
                    clearSelection()
                } label: {
                    Text("Tout désélectionner")
                }
                .buttonStyle(SoftButtonStyle())
            }
            .padding(.top, 6)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Actions

    /// Clic : un seul secret. ⌘-clic : ajoute ou retire. ⇧-clic : plage depuis le dernier clic.
    private func select(_ secret: SecretSummary) {
        listFocused = true
        let flags = NSEvent.modifierFlags
        if flags.contains(.shift), let anchor {
            selectRange(from: anchor, to: secret.id)
            cursor = secret.id
        } else if flags.contains(.command) {
            if selection.contains(secret.id) {
                selection.remove(secret.id)
            } else {
                selection.insert(secret.id)
            }
            anchor = secret.id
            cursor = secret.id
        } else {
            selectOnly(secret.id)
        }
    }

    private func selectOnly(_ id: SecretSummary.ID) {
        selection = [id]
        anchor = id
        cursor = id
    }

    private func clearSelection() {
        selection = []
        anchor = nil
        cursor = nil
    }

    private func selectRange(from start: SecretSummary.ID, to end: SecretSummary.ID) {
        let list = vault.secrets
        guard let from = list.firstIndex(where: { $0.id == start }),
              let to = list.firstIndex(where: { $0.id == end }) else { return }
        selection = Set(list[min(from, to)...max(from, to)].map(\.id))
    }

    /// Un clic droit ou le bouton de la fiche : supprime la sélection si le secret en fait partie.
    private func requestDelete(_ secret: SecretSummary) {
        secretsToDelete = selection.contains(secret.id) && selection.count > 1 ? selectedSecrets : [secret]
    }

    private func toggleReveal(_ secret: SecretSummary) {
        if revealed[secret.id] != nil {
            revealed[secret.id] = nil
        } else if let value = vault.value(of: secret) {
            revealed[secret.id] = value
        }
    }

    private func moveSelection(_ delta: Int, extending: Bool) {
        let list = vault.secrets
        guard !list.isEmpty else { return }
        guard let current = list.firstIndex(where: { $0.id == cursor }) else {
            selectOnly((delta > 0 ? list.first : list.last)!.id)
            return
        }
        let target = list[min(max(current + delta, 0), list.count - 1)].id
        if extending, let anchor {
            selectRange(from: anchor, to: target)
            cursor = target
        } else {
            selectOnly(target)
        }
    }

    private func copy(_ secret: SecretSummary, _ format: VaultViewModel.CopyFormat) {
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

// MARK: - Ligne de secret

private struct SecretRow: View {
    let secret: SecretSummary
    let nameWidth: CGFloat
    let isSelected: Bool
    /// Les boutons œil et copie restent visibles seulement quand ce secret est le seul sélectionné.
    let showsActions: Bool
    let revealedValue: String?
    let onSelect: () -> Void
    let onToggleReveal: () -> Void
    let onCopy: (VaultViewModel.CopyFormat) -> Void
    let onDelete: () -> Void
    let onRename: (String) -> Bool

    @State private var hovering = false
    @State private var isEditing = false
    @State private var draft = ""
    @FocusState private var fieldFocused: Bool

    private var isRevealed: Bool { revealedValue != nil }

    var body: some View {
        HStack(spacing: 10) {
            nameView
                .frame(width: nameWidth, alignment: .leading)
            Text(revealedValue ?? Mask.text)
                .font(.secretValueCompact)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                Button(action: onToggleReveal) {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                }
                .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur")
                Button {
                    onCopy(.value)
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .help("Copier la valeur")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(isSelected ? Color.brand : Color.secondary)
            .opacity(showActions ? 1 : 0)
            .allowsHitTesting(showActions)
        }
        .padding(.horizontal, 12)
        .frame(height: 30)
        .background(rowBackground, in: RoundedRectangle(cornerRadius: 6))
        .help(secret.description ?? "")
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onTapGesture(count: 2) { startEditing() }
        .onTapGesture(perform: onSelect)
        .contextMenu {
            Button("Renommer") { startEditing() }
            Button("Copier la valeur") { onCopy(.value) }
            Button("Copier NOM=valeur") { onCopy(.dotenvLine) }
            Button(isRevealed ? "Masquer la valeur" : "Afficher la valeur", action: onToggleReveal)
            Divider()
            Button("Supprimer…", role: .destructive, action: onDelete)
        }
    }

    private var showActions: Bool { showsActions || hovering || isRevealed }

    @ViewBuilder
    private var nameView: some View {
        if isEditing {
            TextField("Nom du secret", text: $draft)
                .textFieldStyle(.plain)
                .font(.secretNameCompact)
                .focused($fieldFocused)
                .onSubmit(commit)
                .onExitCommand(perform: cancel)
                .onChange(of: fieldFocused) { _, focused in
                    if !focused { commit() }
                }
        } else {
            Text(secret.name)
                .font(.secretNameCompact)
                .lineLimit(1)
        }
    }

    private func startEditing() {
        onSelect()
        draft = secret.name
        isEditing = true
        DispatchQueue.main.async { fieldFocused = true }
    }

    private func commit() {
        guard isEditing else { return }
        isEditing = false
        let name = draft.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty && name != secret.name { _ = onRename(name) }
    }

    private func cancel() {
        isEditing = false
    }

    private var rowBackground: Color {
        if isSelected { return Color.brand.opacity(0.16) }
        return hovering ? Color.primary.opacity(0.05) : Color.clear
    }
}

// MARK: - Détail d'un secret

/// La fiche d'un secret. La valeur (une fois affichée) et la note se modifient directement
/// dans leur champ : Entrée ou un clic ailleurs enregistre.
struct SecretInspector: View {
    @Environment(VaultViewModel.self) private var vault
    let secret: SecretSummary
    let revealedValue: String?
    let onToggleReveal: () -> Void
    let onCopy: (VaultViewModel.CopyFormat) -> Void
    let onSaveValue: (String) -> Void
    let onSaveNote: (String) -> Void
    let onDelete: () -> Void
    let onMoved: () -> Void

    private enum Field { case value, note }

    @FocusState private var focus: Field?
    @State private var valueDraft = ""
    @State private var noteDraft = ""

    private var isRevealed: Bool { revealedValue != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(secret.name)
                .font(.system(.headline, design: .monospaced))
                .textSelection(.enabled)
                .lineLimit(2)

            field("Valeur") {
                HStack(alignment: .top, spacing: 6) {
                    if isRevealed {
                        TextField("Valeur", text: $valueDraft)
                            .textFieldStyle(.plain)
                            .font(.secretValue)
                            .focused($focus, equals: .value)
                            .onSubmit(commitValue)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Text(Mask.text)
                            .font(.secretValue)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Button {
                        commitValue()
                        onToggleReveal()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(Color.brand)
                    .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur pour la modifier")
                }
                .padding(8)
                .background(Color.brand.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }

            field("Environnement") {
                EnvironmentSwitch(selection: Binding(
                    get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
                    set: { name in
                        guard name != vault.selectedEnvironment?.name else { return }
                        vault.moveSecret(secret, toEnvironmentName: name)
                        onMoved()
                    }
                ))
            }

            field("Note") {
                TextField("Ajouter une note…", text: $noteDraft, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(1...5)
                    .focused($focus, equals: .note)
                    .onSubmit(commitNote)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
            }

            Spacer(minLength: 8)

            VStack(spacing: 8) {
                Button {
                    commitAll()
                    onCopy(.value)
                } label: {
                    Text("Copier la valeur")
                }
                .buttonStyle(BrandButtonStyle(fullWidth: true))
                Button {
                    commitAll()
                    onCopy(.dotenvLine)
                } label: {
                    Text("Copier NOM=valeur")
                }
                .buttonStyle(SoftButtonStyle())
                Divider().padding(.vertical, 2)
                Button(role: .destructive, action: onDelete) {
                    Text("Supprimer le secret")
                }
                .buttonStyle(SoftButtonStyle(role: .destructive))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 28)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear {
            valueDraft = revealedValue ?? ""
            noteDraft = secret.description ?? ""
        }
        .onChange(of: revealedValue) { _, newValue in valueDraft = newValue ?? "" }
        .onChange(of: focus) { old, new in
            if old == .value && new != .value { commitValue() }
            if old == .note && new != .note { commitNote() }
        }
    }

    private func commitValue() {
        guard let current = revealedValue, valueDraft != current, !valueDraft.isEmpty else { return }
        onSaveValue(valueDraft)
    }

    private func commitNote() {
        let trimmed = noteDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed != (secret.description ?? "") else { return }
        onSaveNote(trimmed)
    }

    private func commitAll() {
        commitValue()
        commitNote()
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }
}
