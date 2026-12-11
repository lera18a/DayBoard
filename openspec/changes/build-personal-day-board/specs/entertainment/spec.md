# Spec Delta

## Purpose

Defines the entertainment tile: a daily horoscope from Vedika for the profile
zodiac sign and selected date, a locally generated daily affirmation, a tarot
draw and a dice roll that appear only after the user acts, the rules for
repeating them, and clear entertainment disclaimers.

## ADDED Requirements

### Requirement: Daily horoscope

When a birth date is saved, the application SHALL request the daily horoscope
for the calculated zodiac sign, the selected date and the active locale, and
SHALL show the prediction, theme, energy rating, lucky color and lucky number.

#### Scenario: Horoscope for the selected date

- **WHEN** the user selects 5 December and has a saved Aries birth date
- **THEN** the horoscope request uses the aries sign and the date 2026-12-05 rather than today's date

#### Scenario: Horoscope follows the locale

- **WHEN** the application locale is ru
- **THEN** the horoscope request asks for Russian text and displays the Russian result

#### Scenario: Sign changes with birth date

- **WHEN** the user changes the birth date to a date with a different zodiac sign
- **THEN** the horoscope tile requests the horoscope for the new sign

### Requirement: Horoscope requires a profile

The horoscope SHALL NOT request or invent content before a validated birth date
exists.

#### Scenario: No birth date

- **WHEN** the profile has no birth date
- **THEN** the entertainment tile explains that a birth date is required and shows no horoscope text

### Requirement: Horoscope cache

The application SHALL cache the horoscope per zodiac sign, date and locale and
SHALL NOT repeat the paid request for the same key.

#### Scenario: Reopen the same day

- **WHEN** the user leaves the date and returns to it later in the same session or after a reload
- **THEN** the cached horoscope is shown without a new API request

#### Scenario: Different date

- **WHEN** the user selects another date
- **THEN** the application requests or loads the horoscope for that date

### Requirement: Horoscope failure

When the horoscope source is unavailable or returns an error, the tile SHALL
show a localized notice and a retry control without hiding the rest of the
entertainment tile.

#### Scenario: API error

- **WHEN** Vedika returns an error or cannot be reached
- **THEN** the horoscope area shows the error notice and retry while tarot, dice and affirmation remain usable

#### Scenario: Retry succeeds

- **WHEN** the user retries and the request succeeds
- **THEN** the horoscope is replaced with the result and cached

### Requirement: Keyless demo mode

When no Vedika key is configured, the application SHALL use the keyless Vedika
sandbox, SHALL label the horoscope as demo content and SHALL explain that demo
data does not follow the selected date.

#### Scenario: No key configured

- **WHEN** the application starts without a Vedika API key
- **THEN** the horoscope tile shows sandbox content with a visible «Демо» label and a note about the selected-date limitation

#### Scenario: Key configured

- **WHEN** a Vedika API key is provided
- **THEN** the demo label is removed and requests use the production endpoint

### Requirement: Daily affirmation

The application SHALL show a local daily affirmation for the selected date and
zodiac sign that is deterministic for that day, is available in both locales,
and does not require a network request.

#### Scenario: Same affirmation during the day

- **WHEN** the user reloads or reopens the same date
- **THEN** the same affirmation is shown

#### Scenario: Next date changes the affirmation

- **WHEN** the user selects the next date
- **THEN** the affirmation is recalculated and may show another phrase

### Requirement: Tarot draw after action

The tarot card SHALL appear only after the user performs a draw action, and the
drawn card SHALL show its name, an illustration or symbol and a localized
meaning.

#### Scenario: Initial state

- **WHEN** the user opens a date with no tarot result
- **THEN** the tile shows face-down cards and a draw control without revealing a card

#### Scenario: Draw a card

- **WHEN** the user selects a face-down card and confirms the draw
- **THEN** the chosen card flips and its name and meaning are shown

### Requirement: Tarot repeat rule

The application SHALL store at most one current tarot card per date. A re-draw
SHALL require confirmation, SHALL replace the current card and SHALL keep the
previous draws in a local history.

#### Scenario: Return to the same date

- **WHEN** the user draws a card, leaves the date and returns
- **THEN** the previously drawn card is shown without drawing again

#### Scenario: Re-draw replaces

- **WHEN** the user confirms a re-draw
- **THEN** the day shows the new card and the previous card is recorded in history

#### Scenario: Re-draw cancelled

- **WHEN** the user cancels the re-draw confirmation
- **THEN** the current card stays unchanged

### Requirement: Dice roll after action

The dice SHALL produce a value from 1 to 6 only after the user rolls, SHALL
display it as the day's number, and SHALL store one current value per date.

#### Scenario: Initial dice state

- **WHEN** the user opens a date with no dice result
- **THEN** the tile shows an unrolled die and a roll control

#### Scenario: Roll

- **WHEN** the user presses roll
- **THEN** the die animates and the resulting number from 1 to 6 is shown as the day's number

### Requirement: Dice repeat rule

A re-roll SHALL require confirmation, SHALL replace the current day's number
and SHALL keep previous rolls in a local history.

#### Scenario: Re-roll replaces

- **WHEN** the user confirms a re-roll
- **THEN** the new value becomes the day's number and the previous value appears in history

#### Scenario: Re-roll cancelled

- **WHEN** the user cancels the re-roll confirmation
- **THEN** the current day's number stays unchanged

### Requirement: Entertainment disclaimer

The application SHALL label the horoscope, affirmation, tarot and dice as
entertainment and SHALL NOT present them as predictions, medical advice or
real news.

#### Scenario: Disclaimer visible

- **WHEN** the entertainment tile is rendered
- **THEN** a visible note states that the content is for entertainment only

#### Scenario: No prediction wording

- **WHEN** any entertainment result is displayed
- **THEN** it is not described as a forecast, guarantee or factual news

### Requirement: Repeat rules explained in the interface

The entertainment tile SHALL provide an explanation of the repeat rules for
tarot and dice, including the one-result-per-date rule, replacement on
confirmation and the stored history.

#### Scenario: Open rules

- **WHEN** the user opens the rules control
- **THEN** a localized explanation covers tarot, dice and the one-result-per-date behavior

### Requirement: Per-day entertainment persistence

The application SHALL restore the horoscope, affirmation, tarot card and dice
value for the selected date after a page reload.

#### Scenario: Reload restores results

- **WHEN** the user draws tarot and rolls the dice on 5 December, then reloads with 5 December selected
- **THEN** the same card and the same day's number are shown
