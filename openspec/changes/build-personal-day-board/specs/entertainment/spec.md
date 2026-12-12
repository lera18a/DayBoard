# Spec Delta

## Purpose

Defines the entertainment tile: a FreeHoroscopeAPI horoscope for today
translated to Russian by a local backend, a local daily affirmation, a 78-card
upright tarot draw and a dice roll, all for the current day only, with visible
entertainment disclaimers and explicit no-repeat rules.

## ADDED Requirements

### Requirement: Today-only entertainment

The entertainment tile SHALL always use the current local date and SHALL NOT
change when another calendar day is selected.

#### Scenario: Calendar selects another day

- **WHEN** the user selects a past or future day in the calendar
- **THEN** the entertainment tile still shows today's horoscope, affirmation, tarot and dice

#### Scenario: Next day

- **WHEN** the local date changes
- **THEN** the tile offers a new horoscope, affirmation, tarot card and dice value

### Requirement: Horoscope by sign and date

When a birth date exists, the application SHALL request the daily horoscope for
the calculated zodiac sign, today's local date and the active locale from the
Java backend, and SHALL show the prediction, date, translation-fallback note
when applicable and the FreeHoroscopeAPI attribution.

#### Scenario: Horoscope loaded

- **WHEN** the horoscope request succeeds for a Sagittarius profile
- **THEN** the tile shows the prediction, the date and a link labeled "Powered by FreeHoroscopeAPI"

#### Scenario: Locale switch

- **WHEN** the application locale changes
- **THEN** the horoscope uses the new language and its own cache entry

#### Scenario: Translation unavailable

- **WHEN** the backend returns the English text with `translated: false`
- **THEN** the tile shows the English text plus a localized note that translation is unavailable

### Requirement: Horoscope cache

The application SHALL cache the horoscope on the client per sign, date and
locale and the backend SHALL cache per sign and language, and neither SHALL
repeat the upstream request for the same key while the entry is fresh.

#### Scenario: Reopen today

- **WHEN** the user reloads the page on the same day
- **THEN** the cached horoscope is shown without a new backend request

#### Scenario: Different language

- **WHEN** the user switches the locale
- **THEN** the application uses the cache or one request for that language

### Requirement: Horoscope failure

When the backend is unavailable or returns an error, the horoscope section SHALL
show a localized message and a retry control while tarot, dice and affirmation
remain usable.

#### Scenario: Backend error

- **WHEN** the backend returns an error or cannot be reached
- **THEN** only the horoscope section shows the error and retry

#### Scenario: Retry succeeds

- **WHEN** the user retries and the request succeeds
- **THEN** the horoscope replaces the error and is cached

### Requirement: Horoscope source setup

The horoscope SHALL require no API key in the Flutter application and SHALL
explain in a localized message how to start the backend when it is unreachable;
the rest of the entertainment tile SHALL remain usable.

#### Scenario: Backend not running

- **WHEN** the application starts and the backend is unreachable
- **THEN** the horoscope section shows a localized backend setup hint, no sensitive data is requested and tarot, dice and affirmation stay usable

#### Scenario: Backend running

- **WHEN** the Java backend is running on the configured URL
- **THEN** requests use it for the daily horoscope and translation

### Requirement: Daily affirmation

The application SHALL show a local affirmation for today and the profile zodiac
sign, deterministic for that day, available in both locales and requiring no
network request.

#### Scenario: Same affirmation during the day

- **WHEN** the user reloads or reopens the tile
- **THEN** the same affirmation is shown

#### Scenario: Next day changes it

- **WHEN** the local date changes
- **THEN** the affirmation is recalculated

### Requirement: 78-card tarot deck

The tarot SHALL use a full 78-card deck (22 Major and 56 Minor Arcana) in
upright position only, with a localized name and a short meaning for every card.

#### Scenario: Deck size

- **WHEN** the tarot section renders face-down candidates
- **THEN** it draws from the 78-card upright deck

#### Scenario: Card content

- **WHEN** a card is revealed
- **THEN** its localized name and short meaning are shown

### Requirement: Tarot draw after action

The tarot card SHALL appear only after the user selects one of five face-down
cards, and the result SHALL be stored for today.

#### Scenario: Initial state

- **WHEN** the user opens the tile and has not drawn a card today
- **THEN** five face-down cards are shown with no revealed card

#### Scenario: Draw a card

- **WHEN** the user selects a face-down card
- **THEN** one card is revealed and its name and meaning are shown

#### Scenario: Reload restores the card

- **WHEN** the user reloads the page after drawing
- **THEN** the same card of the day is shown

### Requirement: No tarot repeat

The application SHALL allow only one tarot card per local day and SHALL NOT
offer a re-draw or keep a draw history.

#### Scenario: Card already drawn

- **WHEN** today's card exists
- **THEN** the face-down selection is replaced by the card and a message that a new card is available tomorrow, with no re-draw control

### Requirement: Dice roll after action

The dice SHALL produce one value from 1 to 6 only after the user rolls it,
SHALL display it as today's number and SHALL store it for today.

#### Scenario: Initial dice state

- **WHEN** no dice value exists for today
- **THEN** the tile shows an unrolled die and a roll control

#### Scenario: Roll

- **WHEN** the user presses roll
- **THEN** the die animates and the resulting value from 1 to 6 is shown as today's number

#### Scenario: Reload restores the value

- **WHEN** the user reloads after rolling
- **THEN** the same value is shown

### Requirement: No dice repeat

The application SHALL allow only one dice value per local day and SHALL NOT
offer a re-roll or keep a roll history.

#### Scenario: Value already rolled

- **WHEN** today's dice value exists
- **THEN** the roll control is replaced by the value and a message that a new number is available tomorrow, with no re-roll control

### Requirement: Entertainment disclaimer

The application SHALL label the horoscope, affirmation, tarot and dice as
entertainment and SHALL NOT present them as predictions, medical advice or real
news.

#### Scenario: Disclaimer visible

- **WHEN** the entertainment tile is rendered
- **THEN** a visible note states that the content is for entertainment only

### Requirement: Rules explained in the interface

The entertainment tile SHALL explain the rules: one horoscope, affirmation,
tarot card and dice value per today, no repeats and no stored history.

#### Scenario: Open rules

- **WHEN** the user opens the rules control
- **THEN** a localized explanation covers the one-result-per-day rule and the absence of repeats and history
