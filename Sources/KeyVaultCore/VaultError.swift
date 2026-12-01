import Foundation
import Security

public enum VaultError: Error, LocalizedError {
    case vaultLocked
    case keychainReadFailed(OSStatus)
    case keychainWriteFailed(OSStatus)
    case keychainKeyUnreachable
    case invalidSecretName(String)
    case encryptionFailed
    case decryptionFailed
    case secretNotFound(String)
    case secretAlreadyExists(String)
    case projectNotFound(String)
    case projectAlreadyExists(String)
    case projectContainsSecrets(String)
    case environmentNotFound(String)
    case environmentAlreadyExists(String)
    case environmentContainsSecrets(String)
    case noActiveProject
    case databaseError(String)
    case invalidExportPassphrase
    case keyDerivationFailed(String)
    case snapshotFailed(String)

    public var errorDescription: String? {
        switch self {
        case .vaultLocked:
            return "Le coffre est verrouillé. Déverrouillez-le dans KeyVault puis réessayez."
        case .keychainReadFailed(let status):
            if status == errSecAuthFailed {
                return "Lecture du trousseau refusée (errSecAuthFailed, -25293). Ce n'est en général pas un trousseau verrouillé : l'application n'est plus autorisée à lire la clé du coffre, souvent après une nouvelle signature du code. Ne supprimez surtout pas l'élément du trousseau : la clé du coffre serait perdue et le coffre irrécupérable."
            }
            return "Lecture du trousseau impossible (code \(status)). Si le trousseau de session est verrouillé, déverrouillez-le puis relancez KeyVault."
        case .keychainWriteFailed(let status):
            return "Écriture dans le trousseau impossible (code \(status))."
        case .keychainKeyUnreachable:
            return "Une clé de coffre existe déjà dans le trousseau de session mais elle est illisible, donc elle n'a pas été remplacée. Vérifiez que le trousseau est déverrouillé, puis relancez KeyVault."
        case .invalidSecretName(let name):
            return "Nom de secret invalide : « \(name) ». Utilisez des lettres, des chiffres et _, sans commencer par un chiffre (^[A-Za-z_][A-Za-z0-9_]*$)."
        case .encryptionFailed:
            return "Le chiffrement de la valeur a échoué."
        case .decryptionFailed:
            return "Le déchiffrement de la valeur a échoué. La clé du coffre a peut-être changé."
        case .secretNotFound(let name):
            return "Secret « \(name) » introuvable."
        case .secretAlreadyExists(let name):
            return "Le secret « \(name) » existe déjà."
        case .projectNotFound(let name):
            return "Projet « \(name) » introuvable."
        case .projectAlreadyExists(let name):
            return "Le projet « \(name) » existe déjà."
        case .projectContainsSecrets(let name):
            return "Le projet « \(name) » contient des environnements ou des secrets et ne peut pas être supprimé."
        case .environmentNotFound(let name):
            return "Environnement « \(name) » introuvable."
        case .environmentAlreadyExists(let name):
            return "L'environnement « \(name) » existe déjà dans ce projet."
        case .environmentContainsSecrets(let name):
            return "L'environnement « \(name) » contient des secrets et ne peut pas être supprimé."
        case .noActiveProject:
            return "Aucun projet actif. Sélectionnez un projet."
        case .databaseError(let message):
            return "Erreur de base de données : \(message)"
        case .invalidExportPassphrase:
            return "Mot de passe d'export invalide."
        case .keyDerivationFailed(let message):
            return "Dérivation de la clé d'export impossible : \(message)"
        case .snapshotFailed(let message):
            return "La sauvegarde automatique avant cette modification a échoué, donc rien n'a été modifié : \(message) Vous pouvez désactiver les sauvegardes automatiques dans les Réglages."
        }
    }
}
