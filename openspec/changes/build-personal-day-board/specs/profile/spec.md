# Spec Delta

## Purpose

Defines the personal profile: birth date validation, calculated age and
western zodiac sign, interest selection, localized presentation and persistence
across reloads.

## ADDED Requirements

### Requirement: Birth date validation

The application SHALL accept a birth date only when it is a real calendar date,
is not in the future and is not earlier than 1900-01-01, and SHALL show a
localized validation message otherwise.

#### Scenario: Empty birth date

- **WHEN** the user submits the profile form without a birth date
- **THEN** the application shows a required-field message and does not save the profile

#### Scenario: Future date

- **WHEN** the user enters a date after today
- **THEN** the application rejects it with a localized message and keeps the previous profile value

#### Scenario: Impossible date

- **WHEN** the user enters 31 February
- **THEN** the application rejects it as an invalid calendar date

#### Scenario: Valid leap date

- **WHEN** the user enters 29 February 2000
- **THEN** the application accepts and saves it

### Requirement: Age calculation

The application SHALL calculate the completed age in full years from the saved
birth date in the user's local time zone, without incrementing before the
birthday has occurred.

#### Scenario: Birthday already passed

- **WHEN** today is 11 December and the birth date is 5 March 1996
- **THEN** the displayed age is 30

#### Scenario: Birthday not yet reached

- **WHEN** today is 11 December and the birth date is 20 December 1996
- **THEN** the displayed age is 29

#### Scenario: Birthday is today

- **WHEN** today matches the birth day and month
- **THEN** the displayed age includes the new year

### Requirement: Zodiac sign calculation

The application SHALL derive the western zodiac sign from the saved birth date
using the standard date boundaries and SHALL display the sign name in the
active locale.

#### Scenario: December birth

- **WHEN** the birth date is 11 December
- **THEN** the calculated sign is Sagittarius and the Russian locale shows «Стрелец»

#### Scenario: Sign boundary

- **WHEN** the birth date is 22 August
- **THEN** the calculated sign is Leo

#### Scenario: Next sign boundary

- **WHEN** the birth date is 23 August
- **THEN** the calculated sign is Virgo

### Requirement: Age pluralization

The application SHALL render the age with the correct plural form for the
active locale.

#### Scenario: Russian plural forms

- **WHEN** the calculated age is 1, 2, 5 or 21 in the Russian locale
- **THEN** the label uses «год», «года», «лет» and «год» respectively

### Requirement: Interest selection

The application SHALL let the user select any number of interests from a
predefined list aligned with news categories, SHALL save the selection, and
SHALL allow removing interests later.

#### Scenario: Select interests

- **WHEN** the user selects Technology and Science and saves the profile
- **THEN** both interests are shown as selected after the save

#### Scenario: Remove an interest

- **WHEN** the user deselects Technology and saves
- **THEN** Technology is no longer part of the saved profile

#### Scenario: No interests selected

- **WHEN** the user saves the profile with zero interests
- **THEN** the profile is saved and the news tile states that the feed is ranked without interest matches

### Requirement: Profile persistence

The application SHALL persist the birth date, calculated age, zodiac sign and
selected interests after a page reload.

#### Scenario: Reload restores profile

- **WHEN** the user saves a birth date and interests and then reloads the page
- **THEN** the profile tile shows the same birth date, age, sign and interests

### Requirement: Profile editing

The application SHALL allow changing the saved birth date and SHALL recalculate
age and zodiac sign immediately after saving.

#### Scenario: Changed birth date

- **WHEN** the user changes the birth date from 11 December 1996 to 5 March 1996
- **THEN** the age and zodiac sign update without a reload

#### Scenario: Edited date is invalid

- **WHEN** the user edits the birth date to a future date and tries to save
- **THEN** the application keeps the previously saved valid date
