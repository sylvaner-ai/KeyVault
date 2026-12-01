import Foundation

/// The two environments every project has: `Prod` (where secrets go by default) and `Dev`.
public enum StandardEnvironment {
    public static let prod = "Prod"
    public static let dev = "Dev"
    /// Display and storage order: Dev first, then Prod.
    public static let all = [dev, prod]

    /// Words that mark a secret name as a development or test credential.
    private static let devMarkers = ["sandbox", "dev", "test", "local", "staging", "debug", "demo"]

    /// The environment a secret should land in, judged from its name only.
    /// `STRIPE_SANDBOX_KEY` and `DEV_DATABASE_URL` give `Dev`; everything else gives `Prod`.
    public static func guess(forSecretNamed name: String) -> String {
        let lowered = name.lowercased()
        return devMarkers.contains(where: { lowered.contains($0) }) ? dev : prod
    }

    /// Splits imported pairs by the environment each name points to.
    /// Result order follows `all`; an environment with no pair is left out.
    public static func group(
        _ pairs: [(name: String, value: String)]
    ) -> [(environment: String, pairs: [(name: String, value: String)])] {
        var groups: [(environment: String, pairs: [(name: String, value: String)])] = []
        for environment in all {
            let matching = pairs.filter { guess(forSecretNamed: $0.name) == environment }
            if !matching.isEmpty { groups.append((environment: environment, pairs: matching)) }
        }
        return groups
    }
}
