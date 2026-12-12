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

The dashboard SHALL adapt its layout to the available content width: a single
column below 760 px, and two content columns from 760 px and wider, with no
horizontal scrolling or clipped content. From 760 px the calendar sits to the
left of the profile, habits and events share one column followed by news, and
the entertainment/horoscope column sits to the right of news.

#### Scenario: Narrow screen

- **WHEN** the viewport is 360 px wide
- **THEN** tiles stack in one column in the order profile, calendar, habits, events, news and entertainment, and no content overflows horizontally

#### Scenario: Medium screen

- **WHEN** the viewport is 900 px wide
- **THEN** the calendar is left of the profile and the horoscope/entertainment column is right of news

#### Scenario: Wide screen

- **WHEN** the viewport is 1440 px wide
- **THEN** the compact calendar stays left of the profile and news keeps the entertainment column on its right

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

The application SHALL use a warm beige page background, cream card surfaces,
warm brown primary actions and a soft beige secondary surface in light mode,
with readable contrast and TikTok Sans as the bundled font family. It SHALL
also provide a dark theme with dark espresso surfaces and warm sand accents.

#### Scenario: Primary actions use warm brown

- **WHEN** a primary button or the selected day is rendered in light mode
- **THEN** it uses the warm primary token and has a contrast ratio of at least 4.5:1 against its text

#### Scenario: Text readability

- **WHEN** body text is rendered on the beige background or soft surface in either theme
- **THEN** the measured contrast ratio is at least 4.5:1

#### Scenario: Font is available offline

- **WHEN** the app is loaded without network access
- **THEN** headings and body text still render in TikTok Sans

### Requirement: Theme switching

The application SHALL let the user switch between light and dark themes from
the dashboard and onboarding, SHALL apply the dark theme across every tile,
dialog and sheet, and SHALL persist the choice after a reload. With no saved
choice it SHALL follow the system brightness.

#### Scenario: Switch to dark

- **WHEN** the user taps the theme control in the dashboard app bar
- **THEN** all surfaces, text, cards, dialogs and sheets switch to the dark palette without a reload

#### Scenario: Theme persists

- **WHEN** the user reloads the page after choosing dark
- **THEN** the application starts in dark mode

#### Scenario: First launch

- **WHEN** the app opens without a saved theme choice
- **THEN** it follows the system light or dark setting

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

On first launch, without a saved birth date, the application SHALL show a
blocking onboarding screen and SHALL NOT show the dashboard until a valid birth
date is saved.

#### Scenario: Block the dashboard

- **WHEN** the user opens the application for the first time
- **THEN** the onboarding screen asks for a name, birth date and interests, and no dashboard tiles are shown

#### Scenario: Setup completion

- **WHEN** the user saves a valid birth date for the first time
- **THEN** the onboarding screen closes and the dashboard appears with the calculated zodiac sign

### Requirement: Keyboard and screen-reader access

Interactive controls SHALL be reachable by keyboard, SHALL expose semantic
labels, and SHALL not rely on color alone to communicate state.

#### Scenario: Keyboard navigation

- **WHEN** the user tabs through the dashboard
- **THEN** focus moves through calendar days, habit toggles, news marks and action buttons in a logical order

#### Scenario: State without color

- **WHEN** a habit is completed or a news article is marked interesting
- **THEN** the state is conveyed by an icon or text in addition to color
