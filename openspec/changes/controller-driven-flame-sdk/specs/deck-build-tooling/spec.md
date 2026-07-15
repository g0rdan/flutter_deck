## ADDED Requirements

### Requirement: Project validation
The CLI SHALL validate the source action manifest, generated artifact freshness, Steam development configuration, native SDK prerequisites, and Flutter Linux project configuration before packaging.

#### Scenario: Valid project configuration
- **WHEN** a project contains valid and current action artifacts plus all configured native prerequisites
- **THEN** validation exits successfully and reports the checks performed

#### Scenario: Missing native prerequisite
- **WHEN** the configured Steamworks SDK path lacks a required header or redistributable library
- **THEN** validation fails with the missing item and configuration needed to resolve it

### Requirement: Linux bundle validation
The CLI SHALL inspect a Flutter Linux release bundle for its executable, executable permission, supported architecture, required data and library directories, Steam native library, action manifest, and unresolved dynamic dependencies.

#### Scenario: Incomplete Linux bundle
- **WHEN** a release bundle lacks the Steam native library or action manifest
- **THEN** bundle validation fails before packaging and identifies the missing artifact

#### Scenario: Experience recommendation is unmet
- **WHEN** a bundle can run but project configuration does not meet a Deck experience recommendation
- **THEN** validation emits a warning without claiming a Valve compatibility rating

### Requirement: Deterministic staging package
The packaging command SHALL copy a validated Flutter Linux release bundle and required redistributable artifacts into a clean depot-ready staging directory without modifying the original build output.

#### Scenario: Package valid release bundle
- **WHEN** a developer packages a valid release bundle twice from identical inputs
- **THEN** both staging directories contain the same relative files and launch executable configuration

### Requirement: Controller-driven reference game
The repository SHALL include a twin-stick Flame arena game demonstrating menu and gameplay action sets, movement, aiming, firing, pause and resume, haptics, controller prompts, reconnection, and player-name text entry.

#### Scenario: Play reference game without keyboard or mouse
- **WHEN** the reference game launches with a supported controller
- **THEN** a player can enter gameplay, control the arena, pause, resume, and return to the menu using controller actions only

#### Scenario: Run reference game with mock input
- **WHEN** the reference game launches using the mock backend
- **THEN** its controller flows can be exercised without Steamworks or physical Steam Deck hardware

### Requirement: Steam Deck display profile
The reference game SHALL render without clipped interactive content at 1280x800 and 1280x720 and SHALL support fullscreen launch configuration.

#### Scenario: Render at native Deck resolution
- **WHEN** the reference game runs fullscreen at 1280x800
- **THEN** gameplay, prompts, menus, and text-entry controls remain visible and operable

### Requirement: Release verification guidance
The project SHALL provide a reproducible smoke-test checklist for launching the staged package through Steam, verifying Steam Input and glyphs, and exercising the reference flow on physical Steam Deck hardware.

#### Scenario: Prepare a release candidate
- **WHEN** a maintainer prepares a release candidate
- **THEN** the documented checklist identifies all manual checks that cannot be completed by automated tests
