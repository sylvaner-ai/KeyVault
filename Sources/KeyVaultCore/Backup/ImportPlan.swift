import Foundation

/// How an incoming secret relates to what the vault already holds.
public enum ImportStatus: String, Equatable, Sendable {
    /// Not in the vault yet: it will be added.
    case new
    /// Already there with the same value: nothing to do.
    case unchanged
    /// Already there with a different value: the user decides.
    case conflict
}

/// One line of an import preview. Never carries a secret value.
public struct ImportPlanItem: Equatable, Identifiable {
    public var id: String { key }
    public let key: String
    public let project: String
    public let environment: String
    public let name: String
    public let status: ImportStatus
}

/// Preview of an import, computed before anything is written.
public struct ImportPlan: Equatable {
    public var items: [ImportPlanItem]

    public init(items: [ImportPlanItem]) {
        self.items = items
    }

    public var newCount: Int { items.filter { $0.status == .new }.count }
    public var unchangedCount: Int { items.filter { $0.status == .unchanged }.count }
    public var conflicts: [ImportPlanItem] { items.filter { $0.status == .conflict } }
    public var conflictCount: Int { conflicts.count }
    public var conflictKeys: Set<String> { Set(conflicts.map(\.key)) }
}

/// What to do with conflicts (same name, different value).
public enum DuplicateStrategy: String, CaseIterable, Identifiable, Sendable {
    /// Keep the existing value.
    case ignore
    /// Replace every conflicting value.
    case overwrite
    /// Decide conflict by conflict.
    case choose

    public var id: String { rawValue }
}

public enum ImportItemKey {
    /// Stable identifier of one value: project, environment and secret name.
    public static func make(project: String, environment: String, name: String) -> String {
        [project, environment, name].joined(separator: "\u{1F}")
    }
}
