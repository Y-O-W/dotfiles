# Spec Delta

## MODIFIED Requirements

### Requirement: A failing check blocks the merge
The `main` branch SHALL require the Ubuntu CI run to pass before a pull request is merged, and SHALL NOT require the macOS run. A repository admin's bypass is exempt.

#### Scenario: One run fails
- **WHEN** the Ubuntu run fails on a pull request
- **THEN** GitHub does not offer a normal merge

#### Scenario: The macOS run does not pass
- **WHEN** the macOS run is waiting, cancelled or failed and every required check has passed
- **THEN** GitHub offers a normal merge and the pull request still shows the macOS result
