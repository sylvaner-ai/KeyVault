import Foundation

public struct ActivityLogEntry: Identifiable, Sendable {
    public let id: String
    public let secretName: String
    public let projectName: String
    public let environmentName: String
    public let source: AccessSource
    public let accessedAt: Date
    /// What the caller did to the secret.
    public let action: Action

    public init(
        id: String,
        secretName: String,
        projectName: String,
        environmentName: String,
        source: AccessSource,
        accessedAt: Date,
        action: Action = .read
    ) {
        self.id = id
        self.secretName = secretName
        self.projectName = projectName
        self.environmentName = environmentName
        self.source = source
        self.accessedAt = accessedAt
        self.action = action
    }

    public enum AccessSource: String, Sendable, Codable {
        case app
    }

    public enum Action: String, Sendable, Codable {
        case read, created, updated, deleted, denied
    }
}

/// Narrows an activity-log query. Applied in SQL, not over an already-fetched
/// page, so a filter reaches entries older than the unfiltered listing shows.
public struct ActivityFilter: Sendable, Equatable {
    public var projectName: String?
    public var action: ActivityLogEntry.Action?
    /// Matched against the secret name, and environment name.
    public var search: String

    public init(
        projectName: String? = nil,
        action: ActivityLogEntry.Action? = nil,
        search: String = ""
    ) {
        self.projectName = projectName
        self.action = action
        self.search = search
    }

    public var isEmpty: Bool {
        projectName == nil && action == nil
            && search.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
