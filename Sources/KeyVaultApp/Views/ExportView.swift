import AppKit
import SwiftUI
import KeyVaultCore

/// Export de projets en fichiers `.env` (texte brut) : les projets sélectionnés dans la
/// barre latérale, ou tous. Un seul projet donne un fichier à nommer ; plusieurs projets
/// donnent un fichier par projet, rangés dans un dossier au choix.
struct ExportView: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.dismiss) private var dismiss

    private enum Scope { case selection, all }

    @State private var scope: Scope = .selection
    @State private var confirmedPlaintext = false
    @State private var failure: String?
    @State private var report: VaultViewModel.ExportReport?

    private var projects: [Project] {
        scope == .selection ? vault.targetProjects : vault.projects
    }

    private var canExport: Bool {
        !projects.isEmpty && confirmedPlaintext
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Exporter en .env").font(.headline)

            if let report {
                resultView(report)
            } else {
                formView
            }
        }
        .padding(20)
        .frame(width: 480)
    }

    // MARK: Formulaire

    private var formView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("Projets à exporter", selection: $scope) {
                Text(selectionTitle).tag(Scope.selection)
                Text("Tous les projets (\(vault.projects.count))").tag(Scope.all)
            }
            .pickerStyle(.radioGroup)

            VStack(alignment: .leading, spacing: 4) {
                Text(projectNames)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                Text(projects.count > 1
                     ? "Un fichier .env par projet, avec une section « # [Dev] » et une section « # [Prod] »."
                     : "Un fichier .env, avec une section « # [Dev] » et une section « # [Prod] ».")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Les fichiers contiennent vos valeurs en clair. Supprimez-les dès que vous avez fini.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle("Je comprends que ces fichiers ne sont pas chiffrés", isOn: $confirmedPlaintext)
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

    private var selectionTitle: String {
        let count = vault.targetProjects.count
        return count > 1 ? "Les \(count) projets sélectionnés" : "Le projet sélectionné"
    }

    private var projectNames: String {
        let names = projects.map(\.name)
        guard !names.isEmpty else { return "Aucun projet." }
        let shown = names.prefix(5).joined(separator: ", ")
        return names.count > 5 ? "\(shown) et \(names.count - 5) autre\(names.count - 5 > 1 ? "s" : "")" : shown
    }

    // MARK: Résultat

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
                    if report.destination.hasDirectoryPath {
                        NSWorkspace.shared.open(report.destination)
                    } else {
                        NSWorkspace.shared.activateFileViewerSelecting([report.destination])
                    }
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
        let toExport = projects
        guard let first = toExport.first else { return }

        if toExport.count == 1 {
            let panel = NSSavePanel()
            panel.canCreateDirectories = true
            panel.nameFieldStringValue = EnvFileFormat.fileName(forProject: first.name)
            panel.message = "Choisissez où enregistrer le fichier .env en clair."
            guard panel.runModal() == .OK, let url = panel.url else { return }
            run { try vault.exportProjectEnv(first, to: url) }
        } else {
            let panel = NSOpenPanel()
            panel.canChooseFiles = false
            panel.canChooseDirectories = true
            panel.canCreateDirectories = true
            panel.allowsMultipleSelection = false
            panel.prompt = "Exporter ici"
            panel.message = "Choisissez le dossier où écrire un fichier .env par projet."
            guard panel.runModal() == .OK, let directory = panel.url else { return }
            run { try vault.exportProjectsEnv(toExport, toDirectory: directory) }
        }
    }

    private func run(_ work: () throws -> VaultViewModel.ExportReport) {
        do {
            report = try work()
        } catch {
            failure = "L'export a échoué : \(error.localizedDescription)"
        }
    }
}
