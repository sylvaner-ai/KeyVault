import Foundation

public struct SecretInfo: Codable, Equatable {
    public var name: String
    public var description: String?
    public var icon: String?
    public var category: SecretCategory
    public var agentAccess: AgentAccessPolicy = .allowed
}

/// A secret found by `Vault.searchSecrets`. Metadata only: it never holds a value.
public struct SecretSearchHit: Equatable, Identifiable {
    public var id: String { "\(projectId)/\(name)" }
    public let projectId: String
    public let projectName: String
    public let name: String
    public let description: String?
    public let category: SecretCategory
    /// Environments that hold a value for this secret.
    public let environments: [String]
}
