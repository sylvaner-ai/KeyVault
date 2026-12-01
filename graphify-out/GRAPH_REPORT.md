# Graph Report - KeyVault  (2026-12-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1797 nodes · 4700 edges · 88 communities (63 shown, 25 thin omitted)
- Extraction: 84% EXTRACTED · 16% INFERRED · 0% AMBIGUOUS · INFERRED: 772 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `85660116`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13
- Community 14
- Community 15
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 32
- Community 33
- Community 34
- Community 35
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40
- Community 41
- Community 42
- Community 43
- Community 44
- Community 45
- Community 46
- Community 47
- Community 48
- Community 49
- Community 50
- Community 51
- Community 52
- Community 53
- Community 54
- Community 55
- Community 56
- Community 57
- Community 58
- Community 59
- Community 60
- Community 61
- Community 62
- Community 63
- Community 64
- Community 65
- Community 66
- Community 67
- Community 68
- Community 69
- Community 70
- Community 71
- Community 72
- Community 73
- Community 74
- Community 75
- Community 76
- Community 77
- Community 78
- Community 79
- Community 80
- Community 81
- Community 82
- Community 83
- Community 84
- Community 85
- Community 86

## God Nodes (most connected - your core abstractions)
1. `Vault` - 91 edges
2. `VaultViewModel` - 73 edges
3. `Secret` - 69 edges
4. `VaultError` - 61 edges
5. `Project` - 61 edges
6. `VaultStore` - 56 edges
7. `LokaliteCore` - 55 edges
8. `VaultRequest` - 51 edges
9. `SecretCategory` - 44 edges
10. `CallerContext` - 41 edges

## Surprising Connections (you probably didn't know these)
- `SpyVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/CallerIndependentApprovalTests.swift → Sources/LokaliteCore/VaultService.swift
- `LockGatedVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/DaemonUnlockTests.swift → Sources/LokaliteCore/VaultService.swift
- `StubVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/MCPToolsTests.swift → Sources/LokaliteCore/VaultService.swift
- `.paneBackBar` --calls--> `LinkButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsView.swift → Sources/LokaliteApp/Views/Interaction.swift
- `.compactBody` --calls--> `RowButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift

## Import Cycles
- None detected.

## Communities (88 total, 25 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (18): AgentApprovalCoordinator, SecretInfo, SynchronizedVaultService, VaultService, ApprovalGrantCache, ApprovalRequest, EnvPair, VaultEnvelope (+10 more)

### Community 1 - "Community 1"
Cohesion: 0.07
Nodes (18): RemoteVaultError, daemon, .errorDescription, unexpectedResponse, RemoteVaultService, makeUnixSockaddr(), SocketIO, VaultSocketClient (+10 more)

### Community 2 - "Community 2"
Cohesion: 0.05
Nodes (13): argon2, ExportKDFParameters, VaultCrypto, KeychainStore, Data, ProjectModelTests, VaultConfigurationTests, VaultCryptoTests (+5 more)

### Community 3 - "Community 3"
Cohesion: 0.06
Nodes (19): ReferencePolicyError, .errorDescription, MCPSecretHandoff, HandoffError, .errorDescription, writeFailed, .root, SecretReference (+11 more)

### Community 4 - "Community 4"
Cohesion: 0.10
Nodes (15): VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+7 more)

### Community 5 - "Community 5"
Cohesion: 0.05
Nodes (12): Carbon.HIToolbox, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, GlobalHotkeyManager (+4 more)

### Community 6 - "Community 6"
Cohesion: 0.09
Nodes (30): CLIToolPanel, .body, CopyableCommandLine, .body, DashboardSearchField, .focus, DashboardSecretHeader, .body (+22 more)

### Community 7 - "Community 7"
Cohesion: 0.12
Nodes (4): Vault, .isLocked, .key, .store

### Community 8 - "Community 8"
Cohesion: 0.07
Nodes (20): LokaliteApp, .body, MenuBarIcon, .body, PopoverSecretRow, .secondaryText, VaultPopover, .body (+12 more)

### Community 9 - "Community 9"
Cohesion: 0.07
Nodes (23): ActivityRow, .actionColor, .actionLabel, .body, .relativeTime, .sourceColor, .sourceIcon, .sourceLabel (+15 more)

### Community 10 - "Community 10"
Cohesion: 0.13
Nodes (21): ChipButtonStyle, IconButtonStyle, InteractiveBody, .body, LinkButtonStyle, PressFeedbackStyle, RowButtonStyle, SelectionGlowBar (+13 more)

### Community 11 - "Community 11"
Cohesion: 0.08
Nodes (15): CategoryIconTile, .body, .color, .systemImage, SecretCategory, apiKey, certificate, database (+7 more)

### Community 12 - "Community 12"
Cohesion: 0.07
Nodes (23): SoftwareUpdater, .isAvailable, .detailBadge, .editorCases, .editorHelp, .editorLabel, AppSettingsView, .appVersion (+15 more)

### Community 13 - "Community 13"
Cohesion: 0.09
Nodes (19): MCPToolPanel, .body, SidebarToolsSection, .body, ThemedDropdown, .body, .selectedLabel, BorderedActionButton (+11 more)

### Community 14 - "Community 14"
Cohesion: 0.11
Nodes (10): AppKit, CryptoKit, LocalAuthentication, lokalite, LokaliteCore, Notification.Name, NSView, Notification.Name (+2 more)

### Community 15 - "Community 15"
Cohesion: 0.12
Nodes (14): EnvCommand, Add, Delete, List, Use, InitCommand, ProjectCommand, Add (+6 more)

### Community 16 - "Community 16"
Cohesion: 0.10
Nodes (21): ImportEnvRequest, Mode, createProject, existingProject, ImportEnvView, .body, .canImport, .isCreate (+13 more)

### Community 17 - "Community 17"
Cohesion: 0.16
Nodes (11): approvalTierSkipNotice(), bulkRevealSecrets(), CLIReveal, CLIWrite, enforceAgentRevealPolicy(), ensureNotAgentExfil(), LokaliteCLI, printApprovalTierSkipNotice() (+3 more)

### Community 18 - "Community 18"
Cohesion: 0.21
Nodes (3): LokaliteMCPTools, .definitions, AgentAccessPolicyTests

### Community 19 - "Community 19"
Cohesion: 0.15
Nodes (12): list_logs(), list_signposts(), _point_event(), _read_event_schema(), _read_interval_schema(), _str_of(), analyze(), _pick_schema() (+4 more)

### Community 20 - "Community 20"
Cohesion: 0.07
Nodes (27): GH_TOKEN, HOMEBREW_PR_TOKEN, MACOS_CERT_P12_BASE64, MACOS_CERT_PASSWORD, MACOS_INSTALLER_CERT_P12_BASE64, MACOS_INSTALLER_CERT_PASSWORD, NOTARY_ISSUER_ID, NOTARY_KEY_ID (+19 more)

### Community 21 - "Community 21"
Cohesion: 0.13
Nodes (3): MCPCommand, MCPServer, VaultDaemonLauncher

### Community 22 - "Community 22"
Cohesion: 0.09
Nodes (17): AddSecretView, .body, .detectedCategory, .isValid, DevBadge, .body, CategoryPill, .body (+9 more)

### Community 23 - "Community 23"
Cohesion: 0.11
Nodes (14): .environmentColors, LokaliteLogo, .body, .body, .body, MainProjectIcon, .body, .projectIcon (+6 more)

### Community 24 - "Community 24"
Cohesion: 0.08
Nodes (21): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound, .errorDescription (+13 more)

### Community 25 - "Community 25"
Cohesion: 0.16
Nodes (4): CallerContext, .effectiveAgent, .isAgent, ClientAgentContextTests

### Community 26 - "Community 26"
Cohesion: 0.12
Nodes (15): VaultRequest, add, delete, get, importEnv, list, listEnvironments, listInfo (+7 more)

### Community 27 - "Community 27"
Cohesion: 0.14
Nodes (7): main(), _parse_window(), _resolve_run(), _strip_internal(), analyze(), _first_int(), _first_str()

### Community 29 - "Community 29"
Cohesion: 0.09
Nodes (7): ArgumentParser, AddCommand, DeleteCommand, ImportCommand, ListCommand, SetCommand, ShellCommand

### Community 30 - "Community 30"
Cohesion: 0.18
Nodes (12): angle_grid(), blank(), composite(), dist_grid(), export_icns(), groove(), make_background(), make_icon() (+4 more)

### Community 31 - "Community 31"
Cohesion: 0.25
Nodes (4): ActivityLogEntry, SecretWorkspace, SecretWorkspaceContext, .displayEnvironmentName

### Community 32 - "Community 32"
Cohesion: 0.10
Nodes (20): CodingKeys, color, createdAt, id, name, projectId, CodingKeys, activeEnvironment (+12 more)

### Community 33 - "Community 33"
Cohesion: 0.16
Nodes (5): Foundation, GRDB, Security, VaultStore, Notification.Name

### Community 34 - "Community 34"
Cohesion: 0.14
Nodes (10): analyze(), _pick_schema(), _bytes_to_file(), _clean_process_name(), Column, extract_backtrace(), fmt_attr(), _parse_columns() (+2 more)

### Community 35 - "Community 35"
Cohesion: 0.20
Nodes (9): _build_xctrace_cmd(), _default_trace_name(), _describe_target(), _forward_sigint(), main(), _print_devices(), _print_templates(), _shell_quote() (+1 more)

### Community 36 - "Community 36"
Cohesion: 0.12
Nodes (13): .secretsContent, ActivityFilter, .isEmpty, AccessSource, app, cli, mcp, Action (+5 more)

### Community 37 - "Community 37"
Cohesion: 0.15
Nodes (9): URL, .abbreviatingWithTildeInPath, MCPClient, claude, claudeDesktop, cursor, .displayName, windsurf (+1 more)

### Community 39 - "Community 39"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 40 - "Community 40"
Cohesion: 0.18
Nodes (11): SettingsView, .dashboard, .filteredProjects, .mainDashboard, MainPane, activity, secrets, settings (+3 more)

### Community 41 - "Community 41"
Cohesion: 0.18
Nodes (7): export_schema(), _find_text(), _run_export(), RunInfo, toc(), TraceInfo, version()

### Community 42 - "Community 42"
Cohesion: 0.22
Nodes (3): Darwin, AgentDetection, AgentDetectionTests

### Community 43 - "Community 43"
Cohesion: 0.12
Nodes (3): ClipboardController, SessionPolicy, .footer

### Community 44 - "Community 44"
Cohesion: 0.29
Nodes (3): SecretValueRecord, VaultStoreDeletionTests, .timestamp

### Community 47 - "Community 47"
Cohesion: 0.25
Nodes (4): ActivityLogRecord, ConfigRecord, ProjectRecord, SecretRecord

### Community 49 - "Community 49"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 51 - "Community 51"
Cohesion: 0.20
Nodes (6): CopyFormat, dotenvLine, exportLine, value, EnvFileFormat, EnvFileFormatTests

### Community 52 - "Community 52"
Cohesion: 0.26
Nodes (5): analyze(), fanin_for(), _fmt(), first_present(), in_window()

### Community 53 - "Community 53"
Cohesion: 0.23
Nodes (5): build(), _build_time_profile_index(), _correlate_event(), _swiftui_overlaps(), _time_profile_hot_symbols()

### Community 54 - "Community 54"
Cohesion: 0.42
Nodes (10): render(), _render_causes(), _render_correlations(), _render_hangs(), _render_hitches(), _render_swiftui(), _render_time_profiler(), _short_thread() (+2 more)

### Community 56 - "Community 56"
Cohesion: 0.26
Nodes (4): PeerCodeSignature, .isVerified, .verifiedTeamID, PeerCodeSignatureTests

### Community 58 - "Community 58"
Cohesion: 0.25
Nodes (6): analyze(), _bool_text(), _first_int(), _pick_schema(), event_overlaps_window(), str_text()

### Community 59 - "Community 59"
Cohesion: 0.20
Nodes (7): AgentAccessCommand, State, allow, approve, block, .policy, strict

### Community 61 - "Community 61"
Cohesion: 0.31
Nodes (4): InstallCommand, InstallError, .errorDescription, permissionDenied

### Community 62 - "Community 62"
Cohesion: 0.25
Nodes (4): MCPToolCallResult, invalidArguments, success, unknownTool

### Community 63 - "Community 63"
Cohesion: 0.20
Nodes (10): CodingKeys, agentAccess, category, createdAt, description, icon, id, name (+2 more)

### Community 64 - "Community 64"
Cohesion: 0.22
Nodes (8): docs, lifetime, path, primary, sensitive, visibility, recipients_file, version

### Community 66 - "Community 66"
Cohesion: 0.22
Nodes (9): CodingKeys, accessedAt, agent, environmentName, id, peerTeam, projectName, secretName (+1 more)

### Community 69 - "Community 69"
Cohesion: 0.29
Nodes (5): Status, mismatch, unavailable, unsigned, verified

### Community 70 - "Community 70"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 73 - "Community 73"
Cohesion: 0.33
Nodes (6): DashboardProjectRow, .body, .compactBody, .fullBody, .projectIcon, shortPath()

### Community 78 - "Community 78"
Cohesion: 0.40
Nodes (4): VaultConfiguration, .applicationSupportDirectory, .daemonSocketURL, .vaultFileURL

### Community 81 - "Community 81"
Cohesion: 0.50
Nodes (4): Tone, brand, danger, muted

### Community 83 - "Community 83"
Cohesion: 0.67
Nodes (3): Trailing, external, inApp

## Knowledge Gaps
- **240 isolated node(s):** `failure`, `importSummary`, `ok`, `project`, `secret` (+235 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 468 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **25 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Secret` connect `Community 28` to `Community 0`, `Community 1`, `Community 2`, `Community 4`, `Community 5`, `Community 6`, `Community 7`, `Community 8`, `Community 9`, `Community 11`, `Community 12`, `Community 13`, `Community 16`, `Community 17`, `Community 31`, `Community 33`, `Community 38`, `Community 40`, `Community 43`, `Community 45`, `Community 47`, `Community 55`?**
  _High betweenness centrality (0.083) - this node is a cross-community bridge._
- **Are the 16 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 16 INFERRED edges - model-reasoned connections that need verification._
- **What connects `failure`, `importSummary`, `ok` to the rest of the system?**
  _240 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.061175666438824335 - nodes in this community are weakly interconnected._
- **Why does `Project` connect `Community 50` to `Community 0`, `Community 1`, `Community 2`, `Community 4`, `Community 5`, `Community 6`, `Community 7`, `Community 11`, `Community 13`, `Community 16`, `Community 22`, `Community 23`, `Community 28`, `Community 31`, `Community 38`, `Community 40`, `Community 45`, `Community 47`, `Community 55`, `Community 57`, `Community 73`?**
  _High betweenness centrality (0.079) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `Secret` (e.g. with `.copyEnvFile()` and `.exportExcludingApprovalTier()`) actually correct?**
  _`Secret` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06558558558558558 - nodes in this community are weakly interconnected._