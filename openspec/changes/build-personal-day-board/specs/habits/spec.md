# Spec Delta

## Purpose

Defines daily habits: creating, editing and deleting habits, toggling
completion for any past or current selected day, showing per-day state, a
30-day history and the current streak, with persistence across reloads.

## ADDED Requirements

### Requirement: Daily habits

Every habit SHALL be daily: completion is available for every past and current
day and the application SHALL NOT expose a weekday schedule.

#### Scenario: No schedule control

- **WHEN** the user creates or edits a habit
- **THEN** only the name is editable and there is no weekday or frequency selector

#### Scenario: Available every day

- **WHEN** the user selects any past or current day
- **THEN** every habit can be marked for that day

### Requirement: Create habit

The application SHALL let the user create a habit with a required, trimmed
title of 1–60 characters, SHALL reject duplicate titles ignoring case, and
SHALL persist it.

#### Scenario: Create a habit

- **WHEN** the user saves a habit named «Читать 20 минут»
- **THEN** the habit appears in the habits tile with the selected day unmarked

#### Scenario: Empty habit name

- **WHEN** the user submits an empty or whitespace-only name
- **THEN** the application shows a localized required-field message and does not save the habit

#### Scenario: Too long name

- **WHEN** the user submits a name longer than 60 characters
- **THEN** the application shows a localized length message and does not save the habit

#### Scenario: Duplicate name

- **WHEN** the user submits a name that already exists ignoring case and surrounding spaces
- **THEN** the application shows a duplicate-name message and does not create a second habit

### Requirement: Completion for the selected day

The application SHALL record a habit completion against the currently selected
calendar date, not against the moment the toggle was pressed, and SHALL allow
any date from the past through today.

#### Scenario: Mark a past day

- **WHEN** the user selects 3 December and marks a habit as completed
- **THEN** 3 December is stored as completed for that habit and today's state is unchanged

#### Scenario: Mark a date before creation

- **WHEN** the user selects a date earlier than the habit creation date and marks it
- **THEN** that date is stored as completed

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

The application SHALL prevent marking completion for dates after today and
SHALL explain why the control is disabled.

#### Scenario: Future day selected

- **WHEN** the selected date is tomorrow
- **THEN** habit checkboxes are disabled and a localized hint explains that only today and past days can be marked

### Requirement: Completion history

The habit detail view SHALL show a completion history for the 30 days ending on
the selected date, including days before the habit was created.

#### Scenario: History visible

- **WHEN** a habit was completed on 3, 4 and 5 December and the selected date is 5 December
- **THEN** the detail view marks those dates as completed and the other days in the 30-day range as not completed

#### Scenario: History before creation

- **WHEN** a completion exists earlier than the habit creation date
- **THEN** the history shows it as completed rather than neutral

### Requirement: Current streak

The habit SHALL show the current streak: the number of consecutive completed
days ending on the latest completed day on or before the selected date. If no
day is completed, the streak is 0.

#### Scenario: Streak from the latest completed day

- **WHEN** 3, 4 and 5 December are completed, 6 December is selected and not completed
- **THEN** the displayed streak is 3

#### Scenario: Streak stops at a missed day

- **WHEN** 3 and 5 December are completed, 4 December is missed and 5 December is selected
- **THEN** the displayed streak is 1

#### Scenario: No completions

- **WHEN** the habit has no completed days on or before the selected date
- **THEN** the displayed streak is 0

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
- **THEN** the habit and all of its marks disappear from the tile and history

#### Scenario: Cancelled deletion

- **WHEN** the user cancels deletion
- **THEN** the habit and its marks remain unchanged

### Requirement: Empty habits state

When the user has no habits, the habits tile SHALL show an empty state with a
control to create the first habit.

#### Scenario: No habits

- **WHEN** the application has no saved habits
- **THEN** the habits tile explains that no habits exist and offers the create action
