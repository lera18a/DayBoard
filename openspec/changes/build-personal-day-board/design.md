# Design

## Context

See `proposal.md` for motivation and `specs/` for behavior. The starting point
is a Flutter 3.50 web-capable project using the `material_ui` package, with no
architecture, localization, routing, storage or networking yet.

Constraints that shape the design:

- Web is the primary target; data survives reload via browser-local storage.
- Currents API allows browser CORS and needs a key supplied at build time.
- FreeHoroscopeAPI needs no key, allows browser CORS and returns English text
  only. A local Java backend adds Russian translation via LibreTranslate and
  keeps the translation dependency out of the browser.
- Currents free tier: 250 requests/day, 20 articles per request, 7-day window.
- LibreTranslate is self-hosted locally (Python virtual environment, port 5001)
  and downloads English ↔ Russian models on first start.
- The project rules require layered features, bloc, `context.l10n`, sealed
  `AppFailure` with a l10n extension, and no cross-feature imports.
- The only durable process artifacts required by the assignment are README,
  screenshots and an AI work history; OpenSpec changes are the working record.

## Goals / Non-Goals

**Goals:**

- One dashboard page with clearly separated, responsive tiles.
- A testable core: date math, zodiac, age, scoring and entertainment rules are
  pure units independent of Flutter and network.
- Predictable persistence with versioned local documents and graceful recovery
  from corrupt or missing data.
- Transparent personalization: every ranking input is observable in the UI.
- Cheap API usage: cache-first news and horoscope, explicit refresh, no
  request-per-rebuild.

**Non-Goals:**

- No accounts, cross-device sync or authentication.
- No production hosting for the horoscope service; the Java backend runs
  locally next to the Flutter app and only fetches/translates the horoscope.
- No recurring events, reminders, invitations or time-zone conversion for
  events.
- No custom tile ordering or drag-and-drop layout.
- No deep-link routing; the dashboard is a single page with modal sheets and
  dialogs.
- No CMS or generated news; the app never fabricates articles.
- No AI-generated horoscope fallback; only FreeHoroscopeAPI text, with the
  English original shown and labeled when translation fails.

## Decisions

### Feature-first layered structure

```text
lib/
  main.dart                  // bootstrap: storage, dependencies, runApp
  app.dart                   // MaterialApp, locale, theme, providers
  l10n/                      // ARB + generated localizations + context.l10n
  core/
    config/                  // dart-define keys, endpoints, build flags
    domain/                  // DateOnly, shared ids, AppFailure
    network/                 // Dio factory, failure mapping
    storage/                 // KeyValueStore abstraction + shared_preferences
    shared/                  // cross-feature contracts (day selection)
    ui/                      // theme tokens, typography, shared state widgets
    utils/                   // clock, stable hash, result helpers
  features/
    dashboard/presentation/  // composition root for the page
    profile/{domain,data,presentation}
    calendar/{domain,data,presentation}
    habits/{domain,data,presentation}
    news/{domain,data,presentation}
    entertainment/{domain,data,presentation}
```

Reasons: follows the project rules, keeps domain pure, and lets the dashboard
compose features without features importing each other. `dashboard` is the only
place that knows several features at once.

### State management with bloc and a shared day selection

- `ProfileBloc`, `CalendarBloc`, `HabitsBloc`, `NewsBloc`,
  `EntertainmentBloc`, plus `SettingsCubit` for locale.
- `DaySelectionCubit` lives in `core/shared/day_selection` and holds the
  selected `DateOnly`. Calendar writes to it; habits and entertainment listen
  and load their state for that day. This avoids a cross-feature dependency and
  keeps the selected date as a single source of truth.
- The app gate coordinates blocking onboarding (profile missing), while
  `DashboardBloc` handles locale changes and the interest-change → news
  re-rank handoff.
- Repository writes happen after `emit`; UI is not blocked by persistence.

Alternative considered: one large `DashboardBloc`. Rejected because it mixes
unrelated concerns and makes tests slow. Alternative: provider/riverpod.
Rejected to stay consistent with the project's bloc rule.

### Profile model and editing

- Name is optional, trimmed and limited to 60 characters; the greeting falls
  back to an anonymous form.
- Interests are the 12 catalog entries mapped to Currents categories. A new
  profile starts with Technology, Science and Entertainment selected, and the
  user may deselect all of them.
- Onboarding is blocking: until a valid birth date is saved the dashboard is
  not rendered. The initial form saves with a single «Начать» action; after
  that, every name, date or interest change saves immediately without a Save
  button.
- The profile is rendered as two tiles: identity (name, birth date, age,
  zodiac) and interests. Editing happens in a bottom sheet.
- Name edits are debounced by 400 ms; date and interest changes save
  immediately. An invalid or future date is rejected and the previous saved
  date remains.
- Reset is confirmed, clears only the profile and returns to onboarding; other
  local data stays.
- Dates are formatted with `intl` after `initializeDateFormatting()` runs during
  bootstrap, so Russian month names work in the web build.

### Calendar and day selection

- The month grid and the events-of-the-day list are separate tiles. Both read
  the same `DaySelectionCubit`; the calendar writes selection, the events tile
  and later habits/entertainment react to it.
- Weeks start on Monday. A month change selects the first day of the new month;
  the today control returns to today and the current month.
- `CalendarEvent` stores `id`, `title`, `date`, `color`, `description`,
  `startMinutes?` and `endMinutes?`. All-day events have both times null.
  Timed events require a start; the end is optional but must be later. Events
  never cross midnight.
- Five preset colours are stored by enum id and mapped to theme colours in the
  UI.
- Events are persisted as one versioned document through `readAll` / `saveAll`
  to avoid read-modify-write races. Month filtering and ordering are pure
  functions.
- IDs come from an injected generator based on `Clock` plus a counter, so tests
  are deterministic and IDs never collide within a session.
- The event form is a bottom sheet with a date picker, all-day switch, start and
  optional end time pickers, description and colour swatches. Delete is guarded
  by a confirmation.
- The selected day is persisted separately and restored during bootstrap; an
  unreadable stored value falls back to today.

### Habits

- Habits are daily: there is no weekday schedule or frequency field. Completion
  can be toggled for any past date or today; dates before creation are allowed.
- `Habit` stores `id`, `title`, `createdAt` and a set of completed `DateOnly`
  values. Titles are trimmed, 1–60 characters and unique ignoring case.
- The current streak is counted from the latest completed day on or before the
  selected date; a missing selected day does not reset a streak that ended
  earlier.
- The detail sheet shows a 30-day history ending on the selected date. Days
  before creation are shown as completed or not completed, never neutral,
  because marking them is allowed.
- Habits are persisted as one versioned document through `readAll` / `saveAll`
  and follow the shared `DaySelectionCubit` like the calendar.
- Renaming keeps completions; deleting a habit asks for confirmation and
  removes its history.
- The habits tile shows a checkbox, streak badge and overflow actions; the
  history and 30-day grid live in a detail sheet to keep the tile compact.

### News feed

- `CurrentsApiClient` calls `/v1/latest-news` with `language`, `page_size=20`
  and optional comma-separated `category`, using a bearer key from
  `--dart-define`. Missing keys produce a setup state without a request.
- The repository caches one feed per locale under `news-cache-<locale>`, merges
  the baseline and optional category request, deduplicates by id and URL, and
  sorts by publication date. A partial request failure still returns the
  successful articles with `partial = true`.
- The bloc is cache-first. A fresh cache (under 15 minutes) is shown without a
  request; a stale cache is shown immediately and refreshed in the background.
  Manual refresh always requests. Failures keep cached articles and expose a
  source failure banner.
- The tile shows the feed in a fixed-height inner scroll area (560 px), keeps a
  thin "updated" line, and displays a floating scroll-down arrow until the end
  of the list. No bottom banner is used.
- Articles open through a `LinkLauncher` abstraction backed by `url_launcher`;
  tests inject a recording fake. Images use `Image.network` with an error
  placeholder and never block the card.
- Relative publication times use minute/hour/day thresholds; the absolute date
  is available in a tooltip.
- Ranking, marks, reasons and the top-20 display are added in the
  personalization group; group 5 fetches and presents the raw feed.

### News personalization

- Ranking is a pure `NewsRanker` over raw articles, interests, marks and the
  current time. Score: interest match 40, category affinity 30, direct mark
  +15/-25, recency 20 over a 7-day window.
- Category affinity normalizes `(likes - dislikes) / 3` into `-1..1`; a mark
  with several categories counts once per mapped interest. Mapping is explicit
  (`programming→technology`, `game→gaming`, `regional→world`,
  `academia→science`; `general`, `opinion` do not match).
- The diversity pass allows at most four articles of one category in the top
  ten, then promotes other categories when available. Tie-break is score,
  publication date, id; scores are rounded to six decimals.
- Marks are stored in one versioned `news-marks` document with article id,
  signal, categories at mark time and timestamp. The same signal removes a mark;
  the other signal replaces it. Disliked articles stay in the pool and are
  demoted, never deleted.
- `NewsBloc` maps interests to Currents categories, configures them before the
  first request, re-ranks cached articles immediately on an interest change and
  then refreshes with the new categories. Manual refresh clears movement.
- Movement compares the previous rank map with the new order; positive means
  moved up. Movement is shown only after interest changes.
- The ranked pool can hold up to 40 articles. The UI shows 20 initially and
  appends the next 20 on scroll; the arrow remains until the pool is exhausted.
- The influence sheet shows selected interests, per-category likes/dislikes,
  mark count, recency and diversity rules, and resets marks after confirmation.
- A dashboard connector watches `ProfileBloc` interests, sends `NewsConfigured`
  before the first `NewsStarted`, and sends `NewsInterestsChanged` afterwards.

### Persistence: versioned JSON in shared_preferences

- `KeyValueStore` interface with a `SharedPreferences` implementation. Web
  storage is `localStorage`, which is sufficient for the expected payload
  (profile, habits, events, marks, 20 cached articles per locale).
- Each repository owns a key and serializes a versioned envelope
  `{ "version": 1, "data": ... }`.
- Writes are awaited in the background after state emission; a failed write is
  reported non-blockingly and retried on the next save.
- Corrupt or unknown-version documents are ignored and replaced with defaults;
  the user sees a one-time, non-blocking notice rather than a crash.
- Bootstrap awaits the first read before `runApp`, so the dashboard never
  flashes empty data for a saved profile.

Alternatives: Hive/Isar (extra dependency and codegen for a small dataset),
drift (SQL overkill), backend (out of scope).

### Local date value object

Use an immutable `DateOnly(year, month, day)` everywhere a calendar day is
stored: selected date, event date, habit completion keys, entertainment
results. It serializes as `YYYY-MM-DD`, compares by value, and never converts
through UTC. `DateTime` is used only for timestamps (fetch time, drawn time) and
is always displayed in local time.

This removes the classic bug where a late-evening event shifts one day after a
round trip.

### News pipeline

```text
Refresh/locale/profile
        |
        v
+----------------------+     2 requests max
| CurrentsNewsSource   | --> latest-news?language=..&category=..&page_size=20
+----------+-----------+     + latest-news?language=.. (diversity baseline)
           |
           v
   merge + dedupe by id/url -> NewsCache {locale, fetchedAt, articles}
           |
           v
+----------------------+     interests, marks, now
| NewsRanker (pure)    | --> ranked articles + reasons + influence summary
+----------+-----------+
           v
      NewsBloc / UI
```

- Two requests per refresh: one constrained by the selected interest
  categories, one broad baseline. If only one succeeds, the feed still renders
  with a partial-source notice. If no interests are selected, only the baseline
  request runs.
- Cache-first: show cached articles immediately, refresh in the background on
  first open; manual refresh always requests.
- Error taxonomy: network/CORS → unavailable, 401 → invalid key, 429 → quota
  with retry-after, 5xx → unavailable, 200 with empty list → empty state.
- The cache stores the raw API articles, never rewritten text. Ranking happens
  locally at display time and never mutates article content.

### Ranking model

Pure `NewsRanker` takes articles, profile interests, marks and a reference
time, and returns sorted items with reasons and a summary.

```text
interestMatch  = article.categories ∩ interests        -> +40
categoryWeight = clamp((likes - dislikes) / 3, -1, 1)  -> +30 * weight
articleMark    = like +15 / dislike -25                -> direct adjustment
recency        = clamp(1 - ageHours / 168, 0, 1)       -> +20 * recency
--------------------------------------------------------------
score = 40·match + 30·weight + direct + 20·recency
```

- Category affinity counts come from article marks, capped at ±3 for
  normalization; the raw counts remain visible in the influence panel.
- Diversity pass: after sorting, at most four articles of one category may
  occupy the top ten; later candidates from other categories are promoted
  deterministically.
- Tie-break: score desc → published desc → article id asc. Scores are rounded
  to six decimals so tests are stable.
- Reasons are generated from the factors that actually contributed: interest
  name, learned positive/negative category count, direct mark, recency label.
  An article always has at least the recency reason.
- After an interest change, the bloc keeps the previous rank per article id and
  shows ↑/↓ movement until the next fetch; this makes recomputation visible.
- Reset adaptation clears marks and derived weights, keeps interests, profile,
  events, habits and the cached feed, then re-ranks the same articles.
- The influence panel renders the summary object, so UI and algorithm cannot
  drift apart.

Alternative: server-side personalization. Rejected: no backend and the
assignment requires visible, explainable logic.

### FreeHoroscopeAPI horoscope with local translation

- Source `GET https://freehoroscopeapi.com/api/v1/get-horoscope/daily?sign=leo`
  returns `data.date`, `data.period`, `data.sign` and `data.horoscope` in
  English. No key and no CORS problem.
- A local Java 21 service (`server/`, port 8082) exposes
  `GET /api/horoscope?sign=leo&lang=en|ru`. It fetches FreeHoroscopeAPI,
  translates `en -> ru` through a local LibreTranslate instance (port 5001)
  when `lang=ru`, and caches by `sign|language` for 6 hours.
- If translation fails, the service returns the English text with
  `translated: false` and `warning: translation_unavailable`; the client shows
  the English text plus a localized note. A horoscope is never fabricated.
- The client cache key remains `sign|date|lang`; payloads are stored in a capped
  map and reused. In-flight requests for the same key share one future.
- The tile always shows the required "Powered by FreeHoroscopeAPI" link to
  `https://freehoroscopeapi.com/`.
- Error mapping: backend unreachable/timeout/5xx → the horoscope section shows
  an error and retry; tarot, dice and affirmation remain usable.
- Locale changes use a separate cache entry and a separate backend request.
- The Java service allows `Access-Control-Allow-Origin: *` for the local Flutter
  web origin and validates the sign and language before calling upstream.

### Local entertainment

- Affirmation: 12+ curated phrases per locale; index from a stable hash of
  `today|sign` modulo the list length. Deterministic, no storage.
- Tarot: full 78-card deck (22 Major + 56 Minor), upright only, with localized
  names and short meanings. Five face-down candidates are shown; tapping one
  lifts and pulses it for ~520 ms, then the draw is persisted and a full-screen
  dialog flips the card open with its name, upright position and meaning. The
  inline card can be tapped again to reopen the dialog. One card per local day,
  no re-draw, no history. The current card is stored with its date.
- Dice: one value 1..6 per local day. The button starts a ~900 ms animation
  that cycles faces before the final value appears; no re-roll and no history.
  The current value is stored with its date.
- The repository stores only today's current tarot and dice. A stored entry
  from another date is treated as empty.
- The tile always shows an entertainment disclaimer and a rules dialog that
  explains the one-result-per-day, no-repeat, no-history behavior.
- `ZodiacSign` moves to `core/domain` so entertainment does not import the
  profile feature.

### Localization and theme

- ARB files for ru and en; generated localizations are never edited by hand.
  `context.l10n` is the only access path. Dates and relative times use `intl`
  with the active locale; age plurals use ICU plural rules.
- Theme tokens live in a `ThemeExtension<AppPalette>` with light and dark
  variants. Light: warm beige background, cream surfaces, soft beige secondary
  surface, warm brown primary and dark espresso ink. Dark: espresso background,
  warm dark surfaces, sand primary and cream ink. Semantic status colors have
  dark-mode variants.
- The app follows the system brightness until the user picks light or dark with
  the app-bar/onboarding control; the choice is stored through the same
  `KeyValueStore` abstraction and restored on reload.
- Contrast is checked against WCAG AA in tests for both palettes, including
  body text on background and soft surfaces and primary button text.
- TikTok Sans is bundled as a variable TTF (SIL OFL) with the license file in
  `assets/fonts`. Weights are applied through `fontVariations`; if the web
  renderer does not honor a variation, the fallback is the nearest static
  weight from the same family, not a different font.
- Dashboard layout (Daybook): at `>= 1180` px a 280–300 px left rail holds the
  profile, compact calendar and habits; the central column holds the day
  timeline followed by news; the 352–388 px right rail holds the horoscope and
  local entertainment. Below 1180 px the blocks stack in that reading order.
  The timeline lists timed events in chronological order with all-day events
  first, shows localized event/habit plural counts and opens the event editor.
- The RU/EN control in the dashboard and onboarding headers persists the chosen
  locale, changes date formatting immediately and sends `NewsLocaleChanged` so
  the feed reloads in the new language. It follows the same `KeyValueStore`
  pattern as the theme choice.
- Motion: 150–300 ms transitions; the tarot selection lift, 700 ms card flip,
  900 ms dice roll, skeleton shimmer and hover lift are skipped or shortened
  when `MediaQuery.disableAnimations` is set.

### API keys and security

- Keys come from `--dart-define`; no key, token or personal data is committed.
- Missing services do not crash the app: Currents shows a setup message, and
  the horoscope shows a localized backend hint while local entertainment stays
  usable.
- External article links open in a new tab with `noopener`; article text is
  rendered as plain text, never as HTML.
- Birth date is personal data stored only in the browser; it is never logged or
  sent anywhere except the zodiac sign to FreeHoroscopeAPI through the local
  backend.
- README documents how to obtain the Currents key, start the Java backend and
  self-host LibreTranslate, plus the fact that client-side Currents keys are
  visible in the browser.

### Testing strategy

- Unit: `DateOnly`, age and zodiac boundaries, plural forms, validation, stable
  hash, affirmation determinism, tarot/dice replacement and history rules,
  ranking (interest boost, positive/negative adaptation, diversity cap,
  determinism), cache serialization and version fallback, HTTP error mapping.
- Widget: responsive layout at 360/900/1440, first-run profile setup, habit
  day switching, event CRUD validation, news loading/empty/error/cached states,
  interest re-rank with movement indicators, reset confirmation, tarot/dice
  reveal and rules, ru/en switch.
- Integration (Chrome): add a habit → recreate the app with the same storage →
  habit and mark persist; change interests → order changes; select a day →
  habits, horoscope, tarot and dice follow it.
- Fakes: hand-written fake repositories and fake HTTP clients; no network,
  clock or random dependencies in tests. Time and randomness are injected.
- Manual check: wide/narrow screenshots, error states with invalid keys, and
  the acceptance script from the assignment.

### Deliverables and process

- `README.md`: setup, key instructions, run/build commands, architecture,
  ranking formula, entertainment rules, known limitations, screenshots.
- `docs/ai-history.md`: chronological log of prompts, decisions, OpenSpec
  changes and verification runs.
- `docs/screenshots/`: wide and narrow dashboards, states, tarot/dice actions.
- Conventional commits per logical step; generated artifacts (`app_router`,
  localizations, build output) are not committed.

## Risks / Trade-offs

- **Client-side API keys are visible** → documented limitation; keys are
  supplied at build time, never committed; a proxy can replace the client later
  behind the same repository interface.
- **Currents free quota is small** → cache-first, two requests per refresh,
  no request per rebuild, explicit refresh, quota error with retry-after.
- **FreeHoroscopeAPI returns English only** → the local Java service translates
  via LibreTranslate and labels the English fallback when translation fails.
- **The horoscope needs two local services** → README and a start script make
  LibreTranslate and the backend one-command operations; the rest of the app
  works without them.
- **Ranking feels arbitrary** → every score component maps to a visible reason;
  the influence panel shows the same summary the algorithm uses; deterministic
  tests pin the behavior.
- **`localStorage` size and corruption** → only compact raw article caches and
  last-10 histories; versioned decode with defaults and a non-blocking notice.
- **Variable font rendering differences on web** → verify in Chrome during the
  first UI task; fall back to static weights of the same family if needed.
- **API category names do not match interest ids exactly** → one explicit
  mapping table with an `other` fallback; unknown categories never crash
  ranking.
- **Cross-feature coupling through the selected date** → the shared day
  selection contract lives in `core/shared`; features only read it, the
  dashboard wires the writes.

## Migration Plan

Fresh application; no legacy data to migrate. Local documents start at version
1 and the decoder ignores unknown versions. Rollback is a branch revert; no
server state or database migration is involved. Before submission, verify a
clean `flutter pub get`, `flutter analyze`, `flutter test`, web build and the
manual acceptance script.

## Open Questions

None blocking the plan. The exact production response shape for a past date
should be captured during the first live-key verification; the cache and demo
fallback already handle the current uncertainty.
