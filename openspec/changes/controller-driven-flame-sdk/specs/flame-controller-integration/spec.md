## ADDED Requirements

### Requirement: Once-per-frame Flame polling
The Flame integration SHALL update the shared input snapshot once at the beginning of each Flame game update and make that snapshot available for the remainder of the frame.

#### Scenario: Flame update reads controller state
- **WHEN** Flame invokes the game update for a new frame
- **THEN** the integration pumps input once before game components consume action state

### Requirement: Polling-oriented action API
The Flame integration SHALL expose pressed, just-pressed, just-released, scalar, and vector queries using generated semantic action identifiers.

#### Scenario: Player moves and fires
- **WHEN** the movement action has a non-zero vector and the fire action transitions to pressed
- **THEN** game code can read the movement vector and one-frame fire transition from the same snapshot

### Requirement: Lifecycle action-set coordination
The Flame integration SHALL allow game lifecycle states to select action sets and SHALL preserve an explicitly selected set across ordinary component updates.

#### Scenario: Pause opens menu controls
- **WHEN** gameplay enters a paused state configured for the menu action set
- **THEN** the integration activates the menu action set before the pause menu accepts input

#### Scenario: Resume restores gameplay controls
- **WHEN** the paused game resumes
- **THEN** the integration restores the gameplay action set before gameplay updates continue

### Requirement: Controller reconnection continuity
The Flame integration SHALL surface controller disconnection and SHALL resume semantic action polling after reconnection without recreating the game instance.

#### Scenario: Active controller reconnects
- **WHEN** the active controller disconnects and a supported controller reconnects
- **THEN** connection state updates and later frames consume actions from the reconnected controller

### Requirement: Testable Flame integration
The Flame integration SHALL operate with the mock backend and SHALL permit tests to advance frames with explicitly supplied input states.

#### Scenario: Test a one-frame action transition
- **WHEN** a test sets a mock digital action to pressed and advances one Flame frame
- **THEN** the game observes exactly one just-pressed transition followed by a held state on later frames

