# Proposal

## Why

The project is an empty Flutter counter template. The test assignment needs a
single personal web dashboard that combines a profile, calendar with events,
habits, real news and entertainment, works after reload, and explains why the
news feed is ordered the way it is. Nothing exists yet, so this change builds
the product end to end.

## What Changes

- Build a Flutter web single-page dashboard with distinct tiles for profile,
  calendar/events, habits, news and entertainment.
- Profile: optional display name, birth date with validation, calculated age and
  zodiac sign, interest selection with a small default set, persisted locally.
- Dashboard: profile is split into two tiles — identity/birth date and
  interests — and every profile change saves immediately after it is made.
- First launch: a blocking onboarding screen asks for the birth date and stays
  until a valid date is saved.
- Profile reset: a confirmed reset action clears the profile and returns the
  user to onboarding.
- Calendar: month grid with day selection, event creation/editing/deletion
  (title, date, optional start/end time, description, color), day agenda and
  month markers. No recurrence, reminders or attendees.
- Habits: create, edit and delete habits, toggle completion for the selected
  day, show per-day state and completion history.
- News: fetch real articles from Currents API in the app locale, show title,
  source, publication time and external link, cache the last successful feed,
  and expose loading, empty, source-unavailable and quota errors.
- Personalization: rank the feed by selected interests, learned category
  affinity from "interesting"/"not interesting" marks, recency and source
  diversity. Show per-article reasons and a panel explaining which data
  influenced the order. Changing interests recomputes the feed; resetting
  adaptation clears the learned weights.
- Entertainment: daily FreeHoroscopeAPI horoscope for the profile sign and
  locale, translated to Russian by a local Java backend with local caching;
  locally generated daily affirmation; local tarot draw with one card per day
  and an explicit re-draw rule; local dice roll shown as the day's number with
  an explicit re-roll rule. All four are labeled as entertainment, never as
  prediction or real news.
- Persist profile, interests, events, habits and their history, news marks,
  adaptation state, cached feed, horoscope cache and per-day tarot/dice
  results across reloads using browser-local storage.
- Localization ru/en with all UI strings in ARB; date and number formatting per
  locale.
- Visual system: white, purple, soft pink and gray-black palette; TikTok Sans
  bundled locally; responsive layouts for narrow, medium and wide screens with
  explicit loading, empty and error states.

## Capabilities

### New Capabilities

- `app-shell`: responsive tile dashboard, theme and typography, ru/en
  localization, cross-cutting loading/empty/error behavior and app-level
  navigation.
- `profile`: birth date validation, age and zodiac calculation, interests,
  profile persistence.
- `calendar`: selected date, month navigation, event CRUD and day agenda.
- `habits`: habit CRUD, per-day completion, history and persistence.
- `news`: Currents API integration, article cards, cache and error states.
- `news-personalization`: interest-based ranking, adaptation from marks,
  ranking explanations, recomputation on interest change, reset of adaptation.
- `entertainment`: daily horoscope, affirmation, tarot and dice, their repeat
  rules, entertainment disclaimers and per-day persistence.

### Modified Capabilities

None. The project has no existing specs.

## Impact

- Replaces the counter demo in `lib/main.dart` with the dashboard app.
- Adds Flutter dependencies: `flutter_bloc`, `dio`, `shared_preferences`,
  `flutter_localizations`, `intl`, `fpdart`.
- Adds ARB files and generated localizations, bundled TikTok Sans font assets
  (SIL OFL) and a web build configuration.
- Adds unit, widget and integration tests, including a reload persistence
  scenario.
- Requires external API keys for full data: `CURRENTS_API_KEY` and
  `CURRENTS_API_KEY`, provided at build/run time and documented in README, plus a keyless local horoscope backend.
- No backend, database or authentication is introduced; all user data is
  browser-local.
