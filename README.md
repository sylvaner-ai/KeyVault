# KeyVault

Gestionnaire de secrets **local** pour macOS : clés d'API, jetons, identifiants de base de données et fichiers `.env`.
Application de barre des menus (SwiftUI), CLI `lokalite` et serveur MCP dans un seul dépôt.

- **Local d'abord** : aucun cloud, aucun compte, aucune télémétrie.
- **Chiffré** : chaque valeur est chiffrée en AES-256-GCM ; la clé du coffre reste dans le trousseau macOS.
- **Sûr à sauvegarder** : exports chiffrés, écriture atomique, sauvegarde automatique avant toute modification destructrice.

KeyVault est un fork de [Lokalite](https://github.com/RubenGlez/lokalite) (licence MIT, © Ruben González Alonso).
La documentation détaillée de la CLI, du serveur MCP et des références de secrets est dans [`docs/lokalite-reference.md`](docs/lokalite-reference.md).

> **Nom des commandes.** L'application s'appelle KeyVault. La commande reste `lokalite`, et le coffre garde son emplacement
> (`~/Library/Application Support/Lokalite`) et son identifiant de trousseau, pour ne casser aucune installation existante.

## Installation

Pas encore de version publiée ni de formule Homebrew pour ce fork : on compile depuis les sources.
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

L'application est créée dans `.build/LokaliteApp.app`. La CLI est dans `.build/release/lokalite`.

Lancer les tests :

```bash
swift test
```

## Premiers pas

1. Ouvrez l'application. Au premier lancement, elle crée la clé du coffre dans votre trousseau.
2. Créez un projet, ou importez un fichier `.env` (« Importer depuis un .env »).
3. Choisissez un environnement (dev, staging, production) et ajoutez vos secrets.
4. Copiez une valeur : le presse-papiers est effacé après un délai réglable.
5. Dans un terminal : `lokalite list`, `lokalite get CLE`, ou `lokalite run -- votre-commande`.

Raccourcis : **⌘K** chercher un projet ou un secret, **⌘F** filtrer les secrets, **⌘N** nouveau secret,
**⇧⌘C** copier le secret sélectionné, **⇧⌘E** exporter, **⌘L** verrouiller.

## Exporter

Bouton **Export** de la barre latérale (ou **⇧⌘E**) :

| Export | Contenu | Protection |
| --- | --- | --- |
| Environnement (`.env`) | L'environnement sélectionné | **En clair** (case de confirmation, fichier en `0600`) |
| Coffre entier | Tous les projets, environnements et secrets | Chiffré par mot de passe (12 caractères minimum, saisi deux fois) |

L'écran de résultat indique la destination, le nombre de secrets et ceux qui ont été exclus.
L'écriture est **atomique** : en cas d'échec, aucun fichier partiel ne reste sur le disque.

En ligne de commande :

```bash
lokalite export --env production --format env --output .env     # en clair, demande confirmation
lokalite backup --all --output coffre.lokalite                  # archive chiffrée du coffre entier
lokalite backup --project mon-projet                            # un projet, environnement actif
```

## Importer et restaurer

- **Import `.env`** (menu « New » ou clic droit sur un projet) : un aperçu classe chaque clé en *Nouveau*, *Identique*
  ou *Différent*. Pour les doublons, choisissez **Ignorer**, **Écraser** ou **Choisir** clé par clé.
  Rien n'est remplacé sans votre accord.
- **Restauration d'une archive** (« Restore from archive… », aussi sur l'écran d'accueil) : choisissez le fichier,
  saisissez le mot de passe, vérifiez l'aperçu, puis restaurez. Utile après une réinstallation ou pour changer de Mac.

```bash
lokalite import .env --env staging           # ignore les doublons (--overwrite pour les remplacer)
lokalite restore coffre.lokalite --dry-run   # aperçu d'une archive complète, sans rien écrire
lokalite restore coffre.lokalite             # restaure ; les valeurs existantes sont conservées
lokalite restore coffre.lokalite --overwrite # remplace les valeurs différentes (confirmation)
```

Les anciennes sauvegardes d'un seul projet (format `0x02`) restent lisibles avec `lokalite restore`.

## Sauvegardes automatiques

Avant toute modification destructrice (suppression, modification d'une valeur, déplacement, écrasement à l'import),
KeyVault enregistre un instantané chiffré dans `~/Library/Application Support/Lokalite/Backups`.

- Chiffré avec la clé du coffre de **ce Mac** ; il ne quitte jamais le Mac et n'est pas lisible ailleurs.
- 10 versions conservées par défaut (de 1 à 50). Aucun instantané si rien n'a changé.
- Si l'instantané ne peut pas être écrit, **la modification est refusée**.
- Réglages et restauration : Réglages → Backups, ou en CLI :

```bash
lokalite snapshots list
lokalite snapshots restore <nom> --dry-run
lokalite snapshots config --keep 20      # ou --on / --off
```

Pour **changer de Mac**, utilisez l'archive à mot de passe (`backup --all`), pas un instantané.

## Sécurité

- **Valeurs** : AES-256-GCM, un nonce aléatoire par valeur. La clé (256 bits) est dans le trousseau, jamais dans le fichier du coffre.
- **Archives** : Argon2id (3 itérations, 64 Mio, parallélisme 1, sel de 32 octets) puis AES-256-GCM.
  L'en-tête est authentifié ; les paramètres hors limites sont refusés avant tout calcul.
- **Fichiers** : écriture atomique, permissions `0600` (dossier des sauvegardes en `0700`).
- **Messages d'erreur et journaux** : aucune valeur de secret, aucun mot de passe.
- **Presse-papiers** : valeurs marquées « concealed » et effacées après un délai court et réglable.
- **Verrouillage** : automatique après inactivité, déverrouillage par Touch ID ou mot de passe du Mac.
- **Agents IA** : quatre niveaux d'accès par secret (autorisé, approbation, strict, bloqué) ; voir la documentation MCP.

## Limites

- **Métadonnées en clair** : noms de secrets, descriptions, noms de projets, chemins liés et journal d'activité
  ne sont pas chiffrés dans `vault.db` (ils s'appuient sur FileVault et les permissions de votre session).
- **Secrets à approbation** : exclus des exports et des archives par mot de passe ; conservés dans les instantanés locaux.
- **Instantanés** : liés à la clé de ce Mac. Restaurer remet les anciennes valeurs et les secrets supprimés ;
  les secrets créés depuis sont conservés.
- **Import et restauration** : non transactionnels. Un instantané est pris avant tout écrasement, ce qui permet de revenir en arrière.
- **Traduction** : l'interface suit la langue du système (anglais, français). Certains messages d'erreur du cœur
  et la sortie de la CLI restent en anglais. Le français n'apparaît que dans l'application empaquetée (`scripts/build-app.sh`).
- **Pas de partage en ligne** : aucune fonction de partage par lien. Pour transmettre des secrets, exportez une archive chiffrée
  et communiquez le mot de passe par un autre canal.
- **Mises à jour** : le canal de mise à jour intégré (Sparkle) et le workflow de release pointent encore vers le projet amont.
  Avant de publier des versions de ce fork, remplacez `SUFeedURL`, `SUPublicEDKey` et les secrets de signature
  (voir `AGENTS.md`).

## Licence

MIT, voir [`LICENSE`](LICENSE). Copyright © 2023 Ruben González Alonso. Dépendances : GRDB (MIT), swift-argument-parser (Apache-2.0),
phc-winner-argon2 (CC0 / Apache-2.0), SymbolPicker (MIT), Sparkle (MIT et licences permissives).
