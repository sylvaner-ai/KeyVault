import SwiftUI
import KeyVaultCore

/// Les résultats d'une recherche, regroupés par projet.
private struct HitGroup: Identifiable {
    let id: String
    let name: String
    let icon: String?
    let hits: [SecretSearchHit]
}

/// Résultats de la recherche dans tous les projets : ils remplacent la vue d'un projet tant que la recherche est active.
struct SearchResultsView: View {
    let query: String
    let hits: [SecretSearchHit]
    let onOpen: (SecretSearchHit) -> Void
    let onClear: () -> Void

    private var groups: [HitGroup] {
        var groups: [HitGroup] = []
        for hit in hits {
            if let last = groups.last, last.id == hit.projectId {
                groups[groups.count - 1] = HitGroup(id: last.id, name: last.name, icon: last.icon, hits: last.hits + [hit])
            } else {
                groups.append(HitGroup(id: hit.projectId, name: hit.projectName, icon: hit.projectIcon, hits: [hit]))
            }
        }
        return groups
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.brandGradient, in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Résultats pour « \(query.trimmingCharacters(in: .whitespaces)) »")
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                    Text("\(hits.count) secret\(hits.count > 1 ? "s" : "") dans tous les projets")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                Button("Fermer la recherche", action: onClear)
                    .buttonStyle(SoftButtonStyle())
                    .fixedSize()
            }
            .padding(.horizontal, 20)
            .padding(.top, 26)
            .padding(.bottom, 14)
            Divider()
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            Text("Clic ou Entrée : ouvrir le secret dans son projet")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(height: ProjectSidebar.footerHeight)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.canvasWash.ignoresSafeArea())
    }

    @ViewBuilder
    private var content: some View {
        if hits.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 1) {
                    ForEach(groups) { group in
                        HStack(spacing: 6) {
                            Image(systemName: group.icon ?? "folder")
                                .foregroundStyle(Color.brand)
                            Text(group.name)
                                .font(.callout.weight(.semibold))
                            Text("\(group.hits.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 10)
                        .padding(.bottom, 4)
                        ForEach(group.hits) { hit in
                            HitRow(hit: hit) { onOpen(hit) }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 6)
            }
        }
    }
}

private struct HitRow: View {
    let hit: SecretSearchHit
    let onOpen: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 10) {
                Text(hit.name)
                    .font(.secretNameCompact)
                    .lineLimit(1)
                    .foregroundStyle(Color.primary)
                EnvironmentPill(name: hit.environment)
                if let note = hit.description, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(height: 30)
            .background(hovering ? Color.primary.opacity(0.05) : Color.clear, in: RoundedRectangle(cornerRadius: 6))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}
