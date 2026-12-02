import Foundation

public struct Secret: Codable, Equatable, Hashable {
    public var id: String
    public var name: String
    public var value: String
    public var description: String?
    public var icon: String?

    public init(
        id: String = UUID().uuidString,
        name: String,
        value: String,
        description: String? = nil,
        icon: String? = nil
    ) {
        self.id = id
        self.name = name
        self.value = value
        self.description = description
        self.icon = icon
    }
}

/// A secret without its value: what lists show. The value is decrypted only on
/// demand, with `Vault.get`, so plaintext does not sit in memory.
public struct SecretSummary: Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let description: String?

    public init(id: String, name: String, description: String?) {
        self.id = id
        self.name = name
        self.description = description
    }
}

/// A secret found by `Vault.searchSecrets`, in any project. Never holds a value.
public struct SecretSearchHit: Identifiable, Equatable {
    public var id: String { "\(projectId)/\(environment)/\(secretId)" }
    public let secretId: String
    public let name: String
    public let description: String?
    public let projectId: String
    public let projectName: String
    public let projectIcon: String?
    public let environment: String

    public init(secretId: String, name: String, description: String?, projectId: String,
                projectName: String, projectIcon: String?, environment: String) {
        self.secretId = secretId
        self.name = name
        self.description = description
        self.projectId = projectId
        self.projectName = projectName
        self.projectIcon = projectIcon
        self.environment = environment
    }
}
