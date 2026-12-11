# Spec Delta

## Purpose

Defines the calendar: a selected date shared with other tiles, a month grid with
event markers and Monday-first weeks, event creation, editing and deletion with
all-day or timed values, and a separate events-of-the-day tile.

## ADDED Requirements

### Requirement: Shared selected date

The dashboard SHALL use one selected date for the calendar, habits and
entertainment tiles, and changing it in the calendar SHALL update the other
tiles immediately.

#### Scenario: Select another day

- **WHEN** the user selects 5 December in the calendar
- **THEN** the habits tile shows marks for 5 December and the entertainment tile shows results for 5 December

#### Scenario: Selected date persists

- **WHEN** the user reloads the page after selecting a date
- **THEN** the same date remains selected

### Requirement: Month grid and Monday-first weeks

The calendar SHALL show a month grid whose weeks start on Monday, SHALL mark
days that have events, and SHALL allow moving to the previous month, the next
month and back to today.

#### Scenario: Week starts on Monday

- **WHEN** a month grid is rendered
- **THEN** the first weekday column is Monday and the last is Sunday

#### Scenario: Event markers

- **WHEN** a month contains events on 3 and 17 December
- **THEN** those day cells show a visible marker

#### Scenario: Navigate months

- **WHEN** the user moves to the next month
- **THEN** the grid shows the next month with its own event markers, the title updates and the selected date becomes the first day of that month

#### Scenario: Return to today

- **WHEN** the user activates the today control
- **THEN** the calendar selects today's date and shows the current month

### Requirement: Event fields and colours

An event SHALL have a required title, the selected date, a five-colour preset,
an optional description, and either an all-day flag or a start time with an
optional end time.

#### Scenario: Create all-day event

- **WHEN** the user saves an event with «Весь день» enabled
- **THEN** the event is stored with no start or end time and shown as an all-day event

#### Scenario: Create timed event

- **WHEN** the user saves an event on 5 December with start 10:00 and end 11:00
- **THEN** the event appears in the events-of-the-day tile as 10:00–11:00 and survives a reload

#### Scenario: Create event with start only

- **WHEN** the user saves an event with start 15:00 and no end time
- **THEN** the event is shown as 15:00 without an end

#### Scenario: Five preset colours

- **WHEN** the user opens the colour control
- **THEN** exactly five preset colours are available and the chosen one is stored with the event

### Requirement: Event validation

The application SHALL reject an event with an empty title, a title longer than
120 characters, a description longer than 500 characters, an end time without a
start time, or an end time that is not later than the start time.

#### Scenario: Missing title

- **WHEN** the user submits an event with an empty title
- **THEN** the application shows a localized required-field message and does not save the event

#### Scenario: End before start

- **WHEN** the user sets the end time earlier than the start time
- **THEN** the application rejects the save with a localized time-order message

#### Scenario: End without start

- **WHEN** no start time is selected
- **THEN** the end-time control is disabled and the event cannot be saved with an end time only

#### Scenario: Same-day only

- **WHEN** the user picks the latest allowed time
- **THEN** no event can cross midnight because the end time must remain on the same date

### Requirement: Edit event

The application SHALL allow editing every event field and SHALL show the
updated values in the events-of-the-day tile and month markers without a
reload.

#### Scenario: Change event time

- **WHEN** the user changes an existing event from 10:00 to 15:00
- **THEN** the list reorders the event and keeps the change after a reload

### Requirement: Delete event

The application SHALL ask for confirmation before deleting an event and SHALL
remove it from the list and markers after confirmation.

#### Scenario: Confirmed deletion

- **WHEN** the user confirms deletion of an event
- **THEN** the event disappears from the events-of-the-day tile and the month marker updates when it was the only event that day

#### Scenario: Cancelled deletion

- **WHEN** the user cancels deletion
- **THEN** the event remains unchanged

### Requirement: Events-of-the-day tile

The dashboard SHALL show the selected day's events in a separate tile from the
month grid, ordered with all-day events first and timed events by start time.

#### Scenario: Ordering

- **WHEN** 5 December has an all-day event, a 15:00 event and a 09:00 event
- **THEN** the tile shows the all-day event first, then 09:00, then 15:00

#### Scenario: Empty day

- **WHEN** the selected day has no events
- **THEN** the tile shows an empty state with a control to create an event

### Requirement: Local calendar dates

The calendar SHALL store and display event dates as local calendar dates and
SHALL NOT shift an event to another day because of time-zone conversion.

#### Scenario: Late evening event

- **WHEN** an event is created at 23:30 local time
- **THEN** it remains assigned to the same local date after a reload
