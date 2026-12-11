# Spec Delta

## Purpose

Defines the personal dashboard shell: how the tiles are arranged on different
screen sizes, which visual language the app uses, how ru/en localization works,
and which cross-cutting loading, empty and error states every data tile
exposes.

## ADDED Requirements

### Requirement: Single-page tile dashboard

The application SHALL present the profile, calendar, habits, news and
entertainment as distinct, visually separable tiles on one personal dashboard
page, without full-page navigation between them.

#### Scenario: All tiles are available on one page

- **WHEN** the user opens the dashboard after completing the profile
- **THEN** profile, calendar with events, habits, news and entertainment tiles are all rendered on the same page

#### Scenario: Distinguishable tiles

- **WHEN** the dashboard is rendered on any supported screen size
- **THEN** each tile has its own heading, surface and boundary so the user can tell calendar, habits, news and entertainment apart

### Requirement: Responsive layout

The dashboard SHALL adapt its layout to the viewport width: a single column
below 720 px, two columns from 720 px to 1099 px, and a multi-column grid at
1100 px and wider, with no horizontal scrolling or clipped content.

#### Scenario: Narrow screen

- **WHEN** the viewport is 360 px wide
- **THEN** tiles stack in one column and no content overflows horizontally

#### Scenario: Medium screen

- **WHEN** the viewport is 900 px wide
- **THEN** the dashboard uses two columns and all tiles remain usable

#### Scenario: Wide screen

- **WHEN** the viewport is 1440 px wide
- **THEN** the dashboard shows a multi-column grid with news and calendar visually dominant

### Requirement: Locale support and switching

The application SHALL support Russian and English, SHALL translate every
user-facing string, and SHALL keep the selected locale after a reload.

#### Scenario: Switch to English

- **WHEN** the user switches the locale from ru to en
- **THEN** all visible interface strings, date formats and relative times change to English without a reload

#### Scenario: Locale persists

- **WHEN** the user reloads the page after switching the locale
- **THEN** the application starts in the previously selected locale

#### Scenario: Default locale

- **WHEN** the user opens the app for the first time and no supported system locale is available
- **THEN** the application uses Russian

### Requirement: Visual system

The application SHALL use white as the page background, purple as the primary
action color, soft pink as the secondary surface, and gray-black as the main
text color, with readable contrast and TikTok Sans as the bundled font family.

#### Scenario: Primary actions use purple

- **WHEN** a primary button or the selected day is rendered
- **THEN** it uses the purple token and has a contrast ratio of at least 4.5:1 against its text

#### Scenario: Text readability

- **WHEN** body text is rendered on white or soft pink surfaces
- **THEN** the measured contrast ratio is at least 4.5:1

#### Scenario: Font is available offline

- **WHEN** the app is loaded without network access
- **THEN** headings and body text still render in TikTok Sans

### Requirement: Cross-cutting data states

Every tile that depends on stored or remote data SHALL display an explicit
loading, empty or error state, and errors SHALL offer a retry action where the
operation can be repeated.

#### Scenario: Loading state

- **WHEN** the news feed is waiting for a response
- **THEN** the news tile shows a loading placeholder instead of an empty area

#### Scenario: Empty state

- **WHEN** the selected day has no events and the user has no habits
- **THEN** the calendar and habits tiles show explanatory empty states with the relevant create action

#### Scenario: Error state with retry

- **WHEN** a remote request fails
- **THEN** the affected tile shows a localized error message and a retry control

### Requirement: First-run profile setup

On first launch, without a saved birth date, the dashboard SHALL ask the user
to enter their birth date before personalized horoscope content is shown, and
SHALL allow the rest of the dashboard to remain usable.

#### Scenario: Prompt for birth date

- **WHEN** the user opens the dashboard for the first time
- **THEN** the profile tile asks for a birth date and the horoscope tile explains that it needs the birth date

#### Scenario: Setup completion

- **WHEN** the user saves a valid birth date for the first time
- **THEN** the horoscope tile starts showing content for the calculated zodiac sign without a reload

### Requirement: Keyboard and screen-reader access

Interactive controls SHALL be reachable by keyboard, SHALL expose semantic
labels, and SHALL not rely on color alone to communicate state.

#### Scenario: Keyboard navigation

- **WHEN** the user tabs through the dashboard
- **THEN** focus moves through calendar days, habit toggles, news marks and action buttons in a logical order

#### Scenario: State without color

- **WHEN** a habit is completed or a news article is marked interesting
- **THEN** the state is conveyed by an icon or text in addition to color
