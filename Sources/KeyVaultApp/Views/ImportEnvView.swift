import AppKit
import SwiftUI
import KeyVaultCore

/// What an `ImportEnvView` should do: create a new project from the `.env`, or
/// import it into an existing project. Carries the parsed file so the sheet can
/// show a key preview without re-reading disk.
struct ImportEnvRequest: Identifiable {
    enum Mode {
        case createProject
        case existingProject(Project)
    }

    let id = UUID().uuidString
    let mode: Mode
    let envURL: URL
    let suggestedProjectName: String
    let suggestedLinkPath: String
    let pairs: [(name: String, value: String)]
}

private struct ImportKey: Identifiable {
    let id = UUID()
    let name: String
    let value: String
    var include: Bool
}

/// Guided `.env` import form. In create mode it collects a project name, target
/// environment, and linked directory; in existing mode it picks the target
/// environment from the project's existing ones. Both let the user prune keys.
struct ImportEnvView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    let request: ImportEnvRequest

    @State private var projectName: String
    @State private var environmentName: String
    @State private var linkPath: String
    @State private var strategy: DuplicateStrategy = .ignore
    @State private var plan: ImportPlan?
    @State private var overwriteChoices: Set<String> = []
    @State private var confirmOverwrite = false
    @State private var keys: [ImportKey]

    init(request: ImportEnvRequest) {
        self.request = request
        _projectName = State(initialValue: request.suggestedProjectName)
        _linkPath = State(initialValue: request.suggestedLinkPath)
        _keys = State(initialValue: request.pairs.map {
            ImportKey(name: $0.name, value: $0.value, include: true)
        })
        switch request.mode {
        case .createProject:
            _environmentName = State(initialValue: "Default")
        case .existingProject(let project):
            _environmentName = State(initialValue: project.activeEnvironment ?? "Default")
        }
    }

    private var isCreate: Bool {
        if case .createProject = request.mode { return true }
        return false
    }

    private var selectedCount: Int { keys.filter(\.include).count }

    private var statusByName: [String: ImportStatus] {
        Dictionary(plan?.items.map { ($0.name, $0.status) } ?? [], uniquingKeysWith: { _, last in last })
    }

    /// Names whose existing value will be replaced, given the strategy and the selected keys.
    private var overwriteNames: Set<String> {
        let included = Set(keys.filter(\.include).map(\.name))
        let conflicts = Set(plan?.conflicts.map(\.name) ?? []).intersection(included)
        switch strategy {
        case .ignore: return []
        case .overwrite: return conflicts
        case .choose: return conflicts.intersection(overwriteChoices)
        }
    }

    private var targetEnvironment: String {
        let env = environmentName.trimmingCharacters(in: .whitespaces)
        return env.isEmpty ? "Default" : env
    }

    private func loadPlan() {
        guard case .existingProject(let project) = request.mode else { return }
        plan = vault.planEnvImport(pairs: request.pairs, projectId: project.id,
                                   environmentName: targetEnvironment)
    }

    private var canImport: Bool {
        selectedCount > 0 && (!isCreate || !projectName.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(isCreate ? "Import keys — new project" : "Import keys")
                    .font(.headline)
                Text(request.envURL.path)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            if isCreate {
                LabeledField("Project name") { TextField("", text: $projectName) }
                LabeledField("Environment") { TextField("", text: $environmentName) }
                LabeledField("Linked directory") { TextField("Optional", text: $linkPath) }
            } else {
                LabeledField("Environment") {
                    Picker("", selection: $environmentName) {
                        ForEach(vault.environments, id: \.name) { env in
                            Text(env.name).tag(env.name)
                        }
                    }
                    .labelsHidden()
                }
            }

            if !isCreate, let plan {
                VStack(alignment: .leading, spacing: 6) {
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
                        Text(strategyHelp)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Divider()

            HStack {
                Text("Keys")
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text("\(selectedCount) of \(keys.count) selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            List {
                ForEach($keys) { $key in
                    HStack {
                        Toggle(isOn: $key.include) {
                            Text(key.name).font(.system(.body, design: .monospaced))
                        }
                        Spacer()
                        if let status = statusByName[key.name], !isCreate {
                            statusBadge(status)
                            if status == .conflict && strategy == .choose {
                                Toggle("Overwrite", isOn: overwriteBinding(for: key.name))
                                    .toggleStyle(.checkbox)
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
            .frame(height: 200)

            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Import") { requestImport() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
                    .disabled(!canImport)
            }
        }
        .padding(20)
        .frame(width: 460)
        .onAppear { loadPlan() }
        .onChange(of: environmentName) { _, _ in
            overwriteChoices = []
            loadPlan()
        }
        .confirmationDialog(
            "Overwrite \(overwriteNames.count) existing secrets?",
            isPresented: $confirmOverwrite,
            titleVisibility: .visible
        ) {
            Button("Overwrite and import", role: .destructive) { performImport() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Their current values will be replaced.")
        }
    }

    private var strategyHelp: String {
        switch strategy {
        case .ignore: return "Existing secrets keep their current value."
        case .overwrite: return "Every secret with a different value is replaced."
        case .choose: return "Tick Overwrite on each secret you want to replace."
        }
    }

    private func overwriteBinding(for name: String) -> Binding<Bool> {
        Binding(
            get: { overwriteChoices.contains(name) },
            set: { isOn in
                if isOn { overwriteChoices.insert(name) } else { overwriteChoices.remove(name) }
            }
        )
    }

    @ViewBuilder
    private func statusBadge(_ status: ImportStatus) -> some View {
        switch status {
        case .new: Text("New").font(.caption).foregroundStyle(.green)
        case .unchanged: Text("Identical").font(.caption).foregroundStyle(.secondary)
        case .conflict: Text("Differs").font(.caption).foregroundStyle(.orange)
        }
    }

    private func requestImport() {
        if !isCreate && !overwriteNames.isEmpty {
            confirmOverwrite = true
        } else {
            performImport()
        }
    }

    private func performImport() {
        let chosen = keys.filter(\.include).map { (name: $0.name, value: $0.value) }
        guard !chosen.isEmpty else { return }
        let env = environmentName.trimmingCharacters(in: .whitespaces)
        let target = env.isEmpty ? "Default" : env

        let summary: ImportSummary?
        switch request.mode {
        case .createProject:
            let link = linkPath.trimmingCharacters(in: .whitespaces)
            summary = vault.createProjectFromEnv(
                name: projectName.trimmingCharacters(in: .whitespaces),
                environmentName: target,
                linkPath: link.isEmpty ? nil : link,
                pairs: chosen,
                overwrite: false
            )
        case .existingProject(let project):
            summary = vault.importEnv(
                pairs: chosen,
                projectId: project.id,
                environmentName: target,
                overwriteNames: overwriteNames
            )
        }

        if summary != nil { dismiss() }
    }
}

private struct LabeledField<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        HStack {
            Text(label)
                .frame(width: 120, alignment: .leading)
                .foregroundStyle(.secondary)
            content
        }
    }
}
