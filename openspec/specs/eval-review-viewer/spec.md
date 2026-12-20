# eval-review-viewer Specification

## Purpose

Sets how the skill eval review page carries the output of the runs it shows, which is untrusted text.

## Requirements

### Requirement: Embedded run data cannot change the page
The eval review page SHALL carry run data so that no value in it can end, extend or add a script or
markup element. The page's scripts SHALL receive every value unchanged.

#### Scenario: Output containing a closing script tag
- **WHEN** an eval output contains `</script><script>alert(1)</script>`
- **THEN** the page's script block stays intact and the text is shown as written

#### Scenario: Output containing an HTML comment opener
- **WHEN** an eval output contains `<!--<script>`
- **THEN** the page's script block ends where the page intends and the text is shown as written
