# Spec Delta

## Purpose

Defines personal habits: creating and managing habits, toggling completion for
the selected day, showing per-day state and completion history, and persisting
everything across reloads.

## ADDED Requirements

### Requirement: Create habit

The application SHALL let the user create a habit with a required, trimmed
name and SHALL persist it.

#### Scenario: Create a habit

- **WHEN** the user saves a habit named «Читать 20 минут»
- **THEN** the habit appears in the habits tile with today's state unmarked

#### Scenario: Empty habit name

- **WHEN** the user submits a habit with an empty or whitespace-only name
- **THEN** the application shows a localized required-field message and does not save the habit

#### Scenario: Duplicate habit name

- **WHEN** the user submits a name that already exists ignoring case
- **THEN** the application shows a duplicate-name message and does not create a second habit

### Requirement: Completion for the selected day

The application SHALL record a habit completion against the currently selected
calendar date, not against the moment the toggle was pressed.

#### Scenario: Mark a past day

- **WHEN** the user selects 3 December and marks a habit as completed
- **THEN** 3 December is stored as completed for that habit and today's state is unchanged

#### Scenario: Unmark a day

- **WHEN** the user unmarks a completed habit on the selected day
- **THEN** only that date's completion is removed

### Requirement: Per-day state on date change

When the selected date changes, the habits tile SHALL show the completion
state of that date for every habit.

#### Scenario: Switch between days

- **WHEN** the user completes a habit on 5 December, then selects 6 December
- **THEN** the habit shows as not completed on 6 December, and returning to 5 December shows it as completed again

#### Scenario: Reload keeps marks

- **WHEN** the user completes a habit on 5 December and reloads the page with 5 December selected
- **THEN** the habit still shows as completed for that date

### Requirement: Future dates cannot be marked

The application SHALL prevent marking habit completion for dates after today
and SHALL explain why the control is disabled.

#### Scenario: Future day selected

- **WHEN** the selected date is tomorrow
- **THEN** habit checkboxes are disabled and a localized hint explains that only today and past days can be marked

### Requirement: Completion history and streak

The habits tile SHALL show a completion history for the habit and SHALL show
the current streak of consecutive completed days ending on the selected date.

#### Scenario: History visible

- **WHEN** a habit was completed on 3, 4 and 5 December
- **THEN** the history view marks those dates as completed and the others as not completed

#### Scenario: Streak calculation

- **WHEN** a habit was completed on 3, 4 and 5 December and the selected date is 5 December
- **THEN** the displayed streak is 3

#### Scenario: Streak stops at a missed day

- **WHEN** a habit was completed on 3 and 5 December but not on 4 December
- **THEN** the streak ending on 5 December is 1

### Requirement: Edit habit

The application SHALL allow renaming a habit and SHALL keep its completion
history after the rename.

#### Scenario: Rename keeps history

- **WHEN** the user renames a habit with existing completions
- **THEN** the new name is shown and the previous completions remain attached to it

### Requirement: Delete habit

The application SHALL ask for confirmation before deleting a habit and SHALL
remove the habit together with its completion history after confirmation.

#### Scenario: Confirmed deletion

- **WHEN** the user confirms deletion of a habit
- **THEN** the habit and all of its marks disappear from the tile

#### Scenario: Cancelled deletion

- **WHEN** the user cancels deletion
- **THEN** the habit and its marks remain unchanged

### Requirement: Empty habits state

When the user has no habits, the habits tile SHALL show an empty state with a
control to create the first habit.

#### Scenario: No habits

- **WHEN** the application has no saved habits
- **THEN** the habits tile explains that no habits exist and offers the create action
