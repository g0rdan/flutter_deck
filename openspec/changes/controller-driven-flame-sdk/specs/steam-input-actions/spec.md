## ADDED Requirements

### Requirement: Manifest-defined semantic actions
The SDK SHALL accept a project manifest containing named action sets and semantic digital and analog actions, and SHALL reject duplicate identifiers, unknown input modes, invalid identifiers, and missing required labels.

#### Scenario: Valid action manifest
- **WHEN** a developer defines menu and gameplay action sets with valid localized actions
- **THEN** the manifest passes validation with every action addressable by its action-set and action identifiers

#### Scenario: Invalid action manifest
- **WHEN** a manifest contains a duplicate action identifier within an action set or an unsupported analog input mode
- **THEN** validation fails with a diagnostic identifying the manifest location and reason

### Requirement: Deterministic generated action artifacts
The generator SHALL produce typed Dart action identifiers and a Steam Input action manifest from the same project manifest, and SHALL produce byte-for-byte equivalent outputs for equivalent input.

#### Scenario: Generate action artifacts
- **WHEN** a developer runs action generation for a valid manifest
- **THEN** the SDK writes typed Dart actions and a Steam-compatible action manifest with matching identifiers and a source digest

#### Scenario: Detect stale action artifacts
- **WHEN** the source manifest changes without regenerating its outputs
- **THEN** validation reports the generated artifacts as stale

### Requirement: Explicit backend initialization
The runtime SHALL initialize through a replaceable backend and SHALL report whether Steam Input and optional capabilities are available.

#### Scenario: Steam backend initializes
- **WHEN** the game is launched with a valid App ID through an available Steam client
- **THEN** initialization succeeds and reports Steam Input as available

#### Scenario: Steam backend is unavailable
- **WHEN** the Steam client, App ID, native library, or required initialization condition is unavailable
- **THEN** initialization returns a typed failure that identifies the unavailable prerequisite

#### Scenario: Mock backend initializes
- **WHEN** a test selects the mock backend
- **THEN** initialization succeeds without Steamworks or a Steam client

### Requirement: Immutable input snapshots
The runtime SHALL publish an immutable snapshot for each input update containing connected controllers, active action sets, digital values, analog values, and digital transitions.

#### Scenario: Digital press transition
- **WHEN** a digital action changes from released in one frame to pressed in the next frame
- **THEN** the next snapshot reports the action as pressed and just pressed for that frame only

#### Scenario: Analog action value
- **WHEN** a controller supplies an analog action value
- **THEN** the snapshot reports its normalized scalar or two-axis value without exposing a physical button binding

#### Scenario: Repeated update in one frame
- **WHEN** input update is requested repeatedly with the same frame token
- **THEN** the runtime returns the same snapshot without pumping callbacks or advancing transitions again

### Requirement: Action-set activation
The runtime SHALL allow a game to activate a generated action set for a controller and SHALL expose the active set in subsequent snapshots.

#### Scenario: Switch from gameplay to menu actions
- **WHEN** the game activates its menu action set while pausing gameplay
- **THEN** subsequent input queries resolve menu actions and the snapshot identifies the menu set as active

### Requirement: Controller origin and glyph resolution
The runtime SHALL identify connected controller types and resolve a display glyph for a semantic action based on its current action origin, with a stable generic fallback when a native glyph is unavailable.

#### Scenario: Active controller changes
- **WHEN** input changes from one supported controller family to another
- **THEN** action glyph resolution updates to the origin for the newly active controller

#### Scenario: Native glyph is unavailable
- **WHEN** the backend cannot provide a native glyph for an action origin
- **THEN** the runtime returns a generic controller glyph without failing the input flow

### Requirement: Haptic feedback
The runtime SHALL allow a game to request bounded haptic feedback for a connected controller and SHALL report unsupported capability without crashing.

#### Scenario: Supported haptic request
- **WHEN** a game requests valid haptic feedback for a controller that supports it
- **THEN** the backend submits the effect to that controller

#### Scenario: Unsupported haptic request
- **WHEN** haptics are unavailable for the selected backend or controller
- **THEN** the request returns an unsupported result and gameplay continues

