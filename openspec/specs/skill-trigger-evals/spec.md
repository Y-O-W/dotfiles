# skill-trigger-evals Specification

## Purpose

Sets how a skill description is tested for whether it makes Claude use the skill, so that the result reflects the description.

## Requirements

### Requirement: Parallel queries don't compete for the trigger
An evaluation run SHALL offer each query exactly one copy of the skill under test, and SHALL count
a use of that copy as a trigger. The run SHALL remove the copy when it ends.

#### Scenario: Several queries in parallel
- **WHEN** an evaluation runs several queries at once and each of them uses the skill
- **THEN** every one of them is counted as triggered

#### Scenario: Run finished
- **WHEN** an evaluation run ends
- **THEN** no temporary copy of the skill is left in the project
