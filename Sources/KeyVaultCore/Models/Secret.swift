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
