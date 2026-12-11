# Spec Delta

## Purpose

Defines the calendar tile: a selected date shared with habits and entertainment,
month navigation with event markers, and creation, editing and deletion of
single events with a day agenda.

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

### Requirement: Month navigation

The calendar SHALL show a month grid, SHALL mark days that have events, and
SHALL allow moving to the previous and next month and back to today.

#### Scenario: Event markers

- **WHEN** a month contains events on 3 and 17 December
- **THEN** those day cells show a visible marker

#### Scenario: Navigate months

- **WHEN** the user moves to the next month
- **THEN** the grid shows the next month with its own event markers and the title updates

#### Scenario: Return to today

- **WHEN** the user activates the today control
- **THEN** the calendar selects today's date and shows the current month

### Requirement: Create event

The application SHALL let the user create an event with a required title, the
selected date, optional start and end time, optional description and a color,
and SHALL persist it.

#### Scenario: Create timed event

- **WHEN** the user saves an event titled «Встреча» on 5 December from 10:00 to 11:00
- **THEN** the event appears in the day agenda at the correct time and survives a reload

#### Scenario: Create all-day event

- **WHEN** the user saves an event with no start or end time
- **THEN** the event is shown as an all-day event in the day agenda

#### Scenario: Missing title

- **WHEN** the user submits an event with an empty title
- **THEN** the application shows a localized required-field message and does not save the event

#### Scenario: End before start

- **WHEN** the user sets the end time earlier than the start time
- **THEN** the application rejects the save with a localized time-order message

### Requirement: Edit event

The application SHALL allow editing every event field and SHALL show the
updated values in the agenda and markers without a reload.

#### Scenario: Change event time

- **WHEN** the user changes an existing event from 10:00 to 15:00
- **THEN** the agenda reorders the event and keeps the change after a reload

### Requirement: Delete event

The application SHALL ask for confirmation before deleting an event and SHALL
remove it from the agenda and markers after confirmation.

#### Scenario: Confirmed deletion

- **WHEN** the user confirms deletion of an event
- **THEN** the event disappears from the day agenda and the month marker updates when it was the only event that day

#### Scenario: Cancelled deletion

- **WHEN** the user cancels deletion
- **THEN** the event remains unchanged

### Requirement: Day agenda

The calendar SHALL show the selected day's events as an agenda ordered with
all-day events first and timed events by start time.

#### Scenario: Ordering

- **WHEN** 5 December has an all-day event, a 15:00 event and a 09:00 event
- **THEN** the agenda shows the all-day event first, then 09:00, then 15:00

#### Scenario: Empty day

- **WHEN** the selected day has no events
- **THEN** the agenda shows an empty state with a control to create an event

### Requirement: Local calendar dates

The calendar SHALL store and display event dates as local calendar dates and
SHALL NOT shift an event to another day because of time-zone conversion.

#### Scenario: Late evening event

- **WHEN** an event is created at 23:30 local time
- **THEN** it remains assigned to the same local date after a reload
