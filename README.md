# KeyVault

Gestionnaire de secrets **local** pour macOS : clés d'API, jetons et identifiants, rangés par projet et par environnement.
Application de barre des menus (SwiftUI). Usage personnel, jamais publiée.

- **Local d'abord** : aucun cloud, aucun compte, aucune télémétrie.
- **Chiffré** : chaque valeur est chiffrée en AES-256-GCM ; la clé du coffre reste dans le trousseau macOS.
- **Sûr à sauvegarder** : exports chiffrés, écriture atomique, sauvegarde automatique avant toute modification destructrice.

KeyVault est un fork de [Lokalite](https://github.com/RubenGlez/lokalite) (licence MIT, © Ruben González Alonso),
réduit à l'essentiel : plus de CLI, de serveur MCP ni d'accès pour agents IA.

> **Coffre.** Le coffre est stocké dans `~/Library/Application Support/KeyVault`,
> sa clé dans le trousseau (`com.keyvault.vault`). Les anciens coffres « Lokalite » ne sont pas repris.

## Installation

Pas de version publiée : on compile depuis les sources.
Prérequis : macOS 14 ou plus récent, Swift 6 (Xcode 16 ou plus).

```bash
git clone https://github.com/sylvaner-ai/KeyVault.git
cd KeyVault
swift build -c release
```

Construire l'application (`.app`, avec la traduction française) :

```bash
scripts/build-app.sh
```

L'application est créée dans `.build/KeyVaultApp.app`.

Lancer les tests :

```bash
swift test
```

## Premiers pas

1. Ouvrez l'application. Au premier lancement, elle crée la clé du coffre dans votre trousseau.
2. Créez un projet, ou importez un fichier (`.env`, `.txt` ou `.md`).
3. Choisissez un environnement (dev, staging, production) et ajoutez vos secrets.
4. Copiez une valeur : le presse-papiers est effacé après un délai réglable.

Raccourcis : **⌘K** chercher un projet ou un secret, **⌘F** filtrer les secrets, **⌘N** nouveau secret,
**⇧⌘C** copier le secret sélectionné, **⇧⌘E** exporter, **⌘L** verrouiller.

## Exporter

Bouton **Export** de la barre latérale (ou **⇧⌘E**) :

| Export | Contenu | Protection |
| --- | --- | --- |
| Environnement (`.env`) | L'environnement sélectionné, `CLE="valeur"` | **En clair** (case de confirmation, fichier en `0600`) |
| Environnement (`.txt`) | L'environnement sélectionné, `CLE=valeur` | **En clair** (idem) |
| Coffre entier | Tous les projets, environnements et secrets | Chiffré par mot de passe (12 caractères minimum, saisi deux fois) |

Le `.txt` écrit `CLE=valeur` ; une valeur avec espace, guillemet, `#`, `\` ou retour à la ligne est entre guillemets.
Le fichier se réimporte à l'identique. L'écriture est **atomique** : en cas d'échec, aucun fichier partiel ne reste.

## Importer et restaurer

- **Import d'un fichier** (menu « New » ou clic droit sur un projet) : choisissez un `.env`, un `.txt` ou un `.md`
  (ou un dossier contenant un `.env`). Un aperçu classe chaque clé en *Nouveau*, *Identique* ou *Différent*.
  Pour les doublons, choisissez **Ignorer**, **Écraser** ou **Choisir** clé par clé. Rien n'est remplacé sans votre accord.
- **Formats lus** :
  - `.env` : `CLE=valeur`, `export CLE=valeur`, guillemets, commentaires `#`.
  - `.txt` et `.md` : `CLE=valeur` ou `CLE: valeur`, puces (`-`, `*`, `1.`), `**CLE**`, `` `CLE` ``,
    tableaux Markdown `| CLE | valeur |`. Les titres, blocs de code et phrases sont ignorés.
  - Une ligne comme `Note: texte` est lue comme une clé : décochez-la dans l'aperçu.
- **Restauration d'une archive** (« Restore from archive… », aussi sur l'écran d'accueil) : choisissez le fichier,
  saisissez le mot de passe, vérifiez l'aperçu, puis restaurez. Utile après une réinstallation ou pour changer de Mac.

## Sauvegardes automatiques

Avant toute modification destructrice (suppression, modification d'une valeur, déplacement, écrasement à l'import),
KeyVault enregistre un instantané chiffré dans `~/Library/Application Support/KeyVault/Backups`.

- Chiffré avec la clé du coffre de **ce Mac** ; il ne quitte jamais le Mac et n'est pas lisible ailleurs.
- 10 versions conservées par défaut (de 1 à 50). Aucun instantané si rien n'a changé.
- Si l'instantané ne peut pas être écrit, **la modification est refusée**.
- Réglages et restauration : Réglages → Backups.

Pour **changer de Mac**, utilisez l'archive à mot de passe (`backup --all`), pas un instantané.

## Sécurité

- **Valeurs** : AES-256-GCM, un nonce aléatoire par valeur. La clé (256 bits) est dans le trousseau, jamais dans le fichier du coffre.
- **Archives** : Argon2id (3 itérations, 64 Mio, parallélisme 1, sel de 32 octets) puis AES-256-GCM.
  L'en-tête est authentifié ; les paramètres hors limites sont refusés avant tout calcul.
- **Fichiers** : écriture atomique, permissions `0600` (dossier des sauvegardes en `0700`).
- **Messages d'erreur et journaux** : aucune valeur de secret, aucun mot de passe.
- **Presse-papiers** : valeurs marquées « concealed » et effacées après un délai court et réglable.
- **Verrouillage** : automatique après inactivité, déverrouillage par Touch ID ou mot de passe du Mac.

## Limites

- **Métadonnées en clair** : noms de secrets, descriptions, noms de projets, chemins liés et journal d'activité
  ne sont pas chiffrés dans `vault.db` (ils s'appuient sur FileVault et les permissions de votre session).
- **Instantanés** : liés à la clé de ce Mac. Restaurer remet les anciennes valeurs et les secrets supprimés ;
  les secrets créés depuis sont conservés.
- **Import et restauration** : non transactionnels. Un instantané est pris avant tout écrasement, ce qui permet de revenir en arrière.
- **Traduction** : l'interface suit la langue du système (anglais, français). Certains messages d'erreur du cœur restent en anglais.
  Le français n'apparaît que dans l'application empaquetée (`scripts/build-app.sh`).
- **Pas de réseau** : l'app ne contacte aucun serveur, n'a pas de mise à jour automatique et ne partage rien.
  Pour changer de Mac, exportez l'archive chiffrée et transmettez le mot de passe par un autre canal.

## Licence

MIT, voir [`LICENSE`](LICENSE). Copyright © 2023 Ruben González Alonso. Dépendances : GRDB (MIT),
phc-winner-argon2 (CC0 / Apache-2.0), SymbolPicker (MIT).
