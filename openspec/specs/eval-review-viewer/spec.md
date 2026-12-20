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

### Requirement: Grading and benchmark values are shown as text
The eval review page SHALL show every value taken from grading or benchmark data as text, so that
no value can add an element or an attribute to the page.

#### Scenario: Markup in a benchmark field
- **WHEN** the benchmark timestamp contains `<img src=x onerror=alert(1)>`
- **THEN** the page shows those characters and adds no image

#### Scenario: A quote in text shown on hover
- **WHEN** grading evidence contains `" onmouseover="alert(1)`
- **THEN** the hover text shows those characters and the element gets no event handler

### Requirement: A spreadsheet preview holds only text and table layout
The preview of a spreadsheet output SHALL show cell contents as text, and SHALL NOT carry markup or
links from the file.

#### Scenario: Markup in formatted text
- **WHEN** a cell with rich text formatting contains `<img src=y onerror=alert(1)>`
- **THEN** the preview shows those characters and adds no image

#### Scenario: A link in a cell
- **WHEN** a cell links to `javascript:alert(1)`
- **THEN** the preview shows the cell text without a link
