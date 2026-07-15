## ADDED Requirements

### Requirement: Controller-aware action prompts
The UI package SHALL render a prompt for a semantic action using the current controller origin and SHALL update the prompt when the active controller or binding origin changes.

#### Scenario: Prompt follows controller family
- **WHEN** the active controller changes while a confirm prompt is visible
- **THEN** the prompt replaces its glyph with the current controller's confirm-action glyph without changing its semantic label

#### Scenario: Glyph loads asynchronously
- **WHEN** a prompt is waiting for a native glyph asset
- **THEN** it reserves stable layout space and displays a generic fallback until the native glyph is ready

### Requirement: Controller-only menu navigation
The UI helpers SHALL enable directional focus movement, activation, cancellation, and focus restoration without requiring mouse or keyboard input.

#### Scenario: Navigate a menu with controller actions
- **WHEN** a player uses directional and confirm actions on a menu
- **THEN** focus moves predictably and the focused control activates

#### Scenario: Restore focus after closing a dialog
- **WHEN** a controller-opened dialog closes
- **THEN** focus returns to the control that opened it when that control remains available

### Requirement: Controller connection state
The UI package SHALL expose controller connection changes and SHALL provide a reusable blocking reconnect presentation for games that require an active controller.

#### Scenario: Active controller disconnects
- **WHEN** a game configured to require a controller loses its active controller
- **THEN** the reconnect presentation receives focus and prevents gameplay commands until a controller reconnects or the player exits

### Requirement: Controller-driven text entry
The SDK SHALL request the Steam on-screen keyboard when available and SHALL provide completion and cancellation results through one Dart API.

#### Scenario: Enter player name through Steam
- **WHEN** a player activates a name field while the Steam text-entry capability is available
- **THEN** the Steam on-screen keyboard opens and accepted text is returned to the field

#### Scenario: Cancel Steam text entry
- **WHEN** the player dismisses the Steam on-screen keyboard without accepting text
- **THEN** the text-entry request completes as cancelled without modifying the field

#### Scenario: Use mock text entry
- **WHEN** the mock backend services a text-entry request
- **THEN** a configurable Flutter fallback returns deterministic accepted or cancelled input for tests

