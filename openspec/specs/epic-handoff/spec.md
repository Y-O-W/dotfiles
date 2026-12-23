# epic-handoff Specification

## Purpose

Sets when the GitHub epic and sub-issues of OpenSpec work are created, and how an agent is reminded of them before it proposes a change.

## Requirements

### Requirement: The epic comes before the first change
For OpenSpec work, the `change-to-github-epic` skill SHALL draft the epic and its sub-issues from the user story and the exploration, without a change folder. Each criterion of the story SHALL be in exactly one sub-issue.

#### Scenario: Epic after exploring
- **WHEN** the user asks for an epic for a user story that has been explored
- **THEN** the skill drafts the epic and sub-issues from the two, with no copied task lists

#### Scenario: Story kept
- **WHEN** an epic is created from a user story
- **THEN** the epic links the story, and the story stays open until the epic is done

#### Scenario: Small work
- **WHEN** the work fits one sub-issue
- **THEN** it becomes a sub-issue of an existing open epic, or is offered as an epic with one sub-issue when none fits

#### Scenario: Other sources of a plan
- **WHEN** SpecKit tasks are finished or a plan mode plan is approved
- **THEN** the skill drafts the epic from that plan, as it does today

### Requirement: Only a new epic needs confirmation
The skill SHALL create no epic, and no sub-issue of a new epic, before the user has confirmed the draft. It SHALL add a sub-issue to an existing epic without asking.

#### Scenario: New epic
- **WHEN** the skill has drafted a new epic
- **THEN** nothing is created until the user confirms

#### Scenario: Change with no sub-issue yet
- **WHEN** a change is being proposed under an existing epic and no sub-issue describes it
- **THEN** the agent creates one without asking

#### Scenario: Sub-issue found during a revision
- **WHEN** a build shows work that belongs in a new sub-issue of its epic
- **THEN** the agent creates it without asking

### Requirement: A reminder fires when a change is proposed
A Claude Code hook SHALL add a reminder to find the sub-issue a change is for, or to create the epic, when an OpenSpec proposal starts. It SHALL NOT block.

#### Scenario: Proposal started by the user
- **WHEN** the user sends `/openspec-propose`
- **THEN** the agent is given the reminder

#### Scenario: Proposal started by the agent
- **WHEN** the agent invokes the `openspec-propose` skill itself
- **THEN** the agent is given the reminder

#### Scenario: Change applied
- **WHEN** the user sends `/openspec-apply-change`
- **THEN** no reminder is added

#### Scenario: Other handoffs
- **WHEN** a plan mode plan is approved or the user sends `/speckit.implement`
- **THEN** the agent is given a reminder, as it is today

#### Scenario: Skill already used
- **WHEN** `change-to-github-epic` has already run in the session
- **THEN** no reminder is added
