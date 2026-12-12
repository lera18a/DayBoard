# Tasks

## 1. Foundation

- [x] 1.1 Add `flutter_bloc`, `dio`, `shared_preferences`, `flutter_localizations`, `intl` and `fpdart` to `pubspec.yaml`; verify `flutter pub get` and `flutter analyze` succeed.
- [x] 1.2 Set up `l10n.yaml`, `app_ru.arb`, `app_en.arb` and `context.l10n`; verify `flutter gen-l10n` generates both locales and a widget test resolves several keys in ru and en.
- [x] 1.3 Add TikTok Sans variable TTF and its OFL license under `assets/fonts`, register the family and the license; verify a widget test renders the family and `flutter analyze` is clean.
- [x] 1.4 Implement warm-beige light and espresso dark theme palettes as a `ThemeExtension`, map them to Material, add a persisted light/dark system-aware mode and a toggle in the dashboard and onboarding; verify contrast unit tests for both palettes, theme persistence and the widget toggle.
- [x] 1.5 Implement `DateOnly`, `AppFailure` with `AppFailureL10n` in the same file, a clock abstraction, stable hash and the `KeyValueStore` interface with a shared_preferences implementation; verify unit tests for date round-trips, failure localization and corrupt-value fallback.
- [x] 1.6 Implement runtime config for `CURRENTS_API_KEY` and `HOROSCOPE_BACKEND_URL` via `--dart-define`, endpoint constants, a Dio factory and HTTP-to-`AppFailure` mapping; verify unit tests cover network, 401, 402, 429, 5xx and empty responses.

## 2. Profile

- [x] 2.1 Implement profile domain: optional display name, interest catalog mapped to Currents categories without preselecting interests, birth-date validation, completed-age calculation and western zodiac calculation; verify unit tests for leap dates, future dates, age before/on/after birthday, name length, empty interests and all sign boundaries.
- [x] 2.2 Implement versioned profile persistence for name, birth date and interests, including clear/reset; verify round-trip, missing-document, corrupt-document and reset unit tests.
- [x] 2.3 Implement `ProfileBloc`: load, blocking onboarding start, immediate save of name, date and interests, validation errors and reset; verify bloc tests for load states, onboarding save, auto-save, invalid date, interest toggle and reset.
- [x] 2.4 Build the identity tile and interests tile with name, formatted birth date, age, zodiac symbol and localized name, interest chips, edit sheet and empty states; verify widget tests for content, editing and ru/en labels.
- [x] 2.5 Build the blocking onboarding screen and app gate that hides the dashboard until a valid birth date is saved; verify widget tests for first launch, invalid date, valid completion and app recreation with the same store.
- [x] 2.6 Add the reset-profile confirmation and verify cancel keeps the profile while confirm returns to onboarding without deleting other local data; verify widget tests for both paths and after a reload.

## 3. Calendar and events

- [x] 3.1 Implement the calendar domain: `CalendarEvent`, five-value `EventColor`, month value object, title/description/time validation, all-day rule, ordering and month filtering; verify unit tests for every validation rule, all-day and start-only events, ordering and month boundaries.
- [x] 3.2 Implement the deterministic ID generator and the selected-day repository/cubit with persisted `DateOnly`; verify unit/bloc tests for unique ids, saved-date restore, invalid saved value fallback and selection persistence.
- [x] 3.3 Implement the versioned calendar repository with `readAll` / `saveAll`; verify round-trip, corrupt document, unknown colour and save-failure unit tests.
- [x] 3.4 Implement `CalendarBloc` with load, retry, month navigation (first day selected), today, shared day selection, create, update, delete and save failures; verify bloc tests for every transition and for persistence across a recreated bloc.
- [x] 3.5 Build the month grid tile with Monday-first weeks, month title, previous/next/today controls, today and selected states, other-month days and event markers; verify widget tests at 360, 900 and 1440 px and a no-overflow check.
- [x] 3.6 Build the separate events-of-the-day tile with the selected date, sorted list, all-day and start-only labels, edit-on-tap and empty state; verify widget tests for ordering, empty state and date switching.
- [x] 3.7 Build the event form bottom sheet with title, date, all-day switch, required start, optional end, description and five colour swatches; verify widget tests for required title, long values, end-before-start, end-without-start and all-day time clearing.
- [x] 3.8 Add delete confirmation, wire both calendar tiles into the temporary dashboard and verify a reload restores events and the selected day; verify widget tests for confirmed/cancelled deletion, ru/en labels and app recreation with the same store.

## 4. Habits

- [x] 4.1 Implement the habit domain: daily habits, trimmed 1–60 character names, case-insensitive duplicates, per-date completion set, toggle, 30-day history and the streak from the latest completed day on or before the selected date; verify unit tests for names, toggles, history ranges, gaps, earlier completions and no-completion streaks.
- [x] 4.2 Implement the versioned habit repository with `readAll` / `saveAll`; verify round-trip, corrupt document, malformed habit skipping and storage-failure tests.
- [x] 4.3 Implement `HabitsBloc` with load, retry, shared day selection, create, rename, toggle, delete, future-date guard and save failures; verify bloc tests for every transition, the any-past-date rule and persistence across a recreated bloc.
- [x] 4.4 Build the habits tile with checkbox rows, streak badge, selected-date heading, create/rename bottom sheet, duplicate and length validation, delete confirmation and empty state; verify widget tests for the full CRUD flow and disabled future dates.
- [x] 4.5 Build the habit detail sheet with a 30-day history grid and streak; verify widget tests for history before creation, gaps, streak values, empty history and ru/en labels.
- [x] 4.6 Wire the habits tile into the temporary dashboard and verify day switching, reload persistence and responsive layout at 360, 900 and 1440 px; verify widget tests for 5 → 6 → 5 December and app recreation with the same store.

## 5. News

- [x] 5.1 Implement the Currents API client with language, page size 20, optional categories, bearer auth, DTO parsing, source fallback, UTC publication dates and malformed-article skipping; verify unit tests for successful parsing, null fields, categories, missing id, unsafe URLs, missing key and transport errors.
- [x] 5.2 Implement the locale-keyed news cache with versioned documents and corrupt-cache recovery; verify round-trip, separate ru/en caches and corrupt-document tests.
- [x] 5.3 Implement the news repository with baseline plus optional category requests, merge, dedupe by id/URL, sorting and partial-failure results; verify repository tests for one/two requests, dedupe, partial success and total failure.
- [x] 5.4 Implement `NewsBloc` with cache-first loading, 15-minute TTL, background refresh, manual refresh, locale switching, category updates, no-key setup and source failures that keep cached articles; verify bloc tests for every state and transition.
- [x] 5.5 Build article cards with image fallback, source, relative time plus absolute tooltip, five-second-safe external links through `LinkLauncher`, and open-in-new-tab behavior; verify widget tests for card content, link opening and missing images.
- [x] 5.6 Build the fixed-height 560 px inner scroll list with a floating scroll-down arrow that hides at the end; verify widget tests for the arrow, scrolling and long feeds.
- [x] 5.7 Build loading, empty, error, quota, cached-feed, partial, and missing-key setup states with the run command and a README action; verify widget tests for each state, the README link, ru/en labels, and responsive layout at 360/900/1440 px.

## 6. Personalization

- [x] 6.1 Implement the pure `NewsRanker`: interest score, category affinity, direct mark adjustment, recency score, diversity cap, deterministic tie-break, category mapping and reason generation; verify unit tests for every factor, diversity, mapping and stable ordering.
- [x] 6.2 Implement the influence summary (active interests, positive/negative category counts, total marks, recency window, reset availability) as part of the ranker output; verify unit tests for summary accuracy and at least one reason per article.
- [x] 6.3 Implement mark persistence by article id with categories and timestamps, including toggle, replace, storage-failure and clear; verify unit tests for adaptation in both directions, multi-category marks and reload.
- [x] 6.4 Integrate ranking into `NewsBloc`, configure interests before the first request, recompute immediately on interest change, refresh with categories in the background, keep disliked articles demoted, and track movement; verify bloc tests for configuration, interest change, marks, reset and movement.
- [x] 6.5 Implement the influence panel with interests, learned counts, rules, mark total and reset confirmation; verify widget tests for panel contents, cancel keeping marks and confirm clearing marks while keeping the feed.
- [x] 6.6 Connect profile interests through the dashboard, show the top 20 initially, append the next 20 on scroll, keep the arrow until the pool is exhausted, and verify widget tests for pagination, reasons, marks, ru/en and responsive layout.

## 7. Entertainment

- [x] 7.1 Implement the Java backend (`server/`) for `GET /api/horoscope?sign&lang`: validate input, fetch FreeHoroscopeAPI `/api/v1/get-horoscope/daily`, translate `en -> ru` through local LibreTranslate, cache by sign/language and return CORS headers plus attribution; verify JUnit tests for sign/language validation, translation, fallback and caching.
- [x] 7.2 Implement the Flutter backend client and horoscope caching per sign/date/lang with a capped cache, in-flight de-duplication and manual retry; verify unit tests for request parameters, translated/fallback responses, transport failures and a repeated selection making no second request.
- [x] 7.3 Implement the local affirmation catalog for ru/en with deterministic date+sign selection; verify unit tests for stability within a day, range and both locales.
- [x] 7.4 Implement the 78-card upright tarot deck with localized Major/Minor names and short meanings, five face-down candidates, one card per day, no repeat and no history; verify unit and bloc tests for deck size, draw, ignored second draw and persistence.
- [x] 7.5 Implement the dice roll with one value 1..6 per day, no re-roll and no history; verify unit and bloc tests for range, ignored second roll and persistence.
- [x] 7.6 Build the entertainment tile: today-only heading, disclaimer, horoscope loading/error/translation-fallback states, FreeHoroscopeAPI attribution, affirmation, animated face-down tarot selection with a full-screen card reveal, animated dice roll, rules dialog and save feedback; verify widget tests for hidden initial state, dice animation, full-screen reveal, rules, error retry, fallback note and both locales.
- [x] 7.7 Verify today-only behavior, sign and locale changes, per-day restoration after reload and responsive layout at 360/900/1440 px; verify widget tests for app recreation and no-repeat results.

## 8. Dashboard shell

- [x] 8.1 Compose the Daybook dashboard: a left rail with profile, compact calendar and habits; a central day timeline followed by news; and a right horoscope/entertainment rail; verify widget tests at 360, 816, 900 and 1440 px for ordering and overflow.
- [x] 8.2 Add the RU/EN language control in the dashboard and onboarding headers with persistence, localized date/number formatting and a news-feed locale change; verify unit tests for locale persistence and a widget test that switches the visible language.
- [ ] 8.3 Apply shared loading, empty and error widgets consistently and add focus order, semantic labels and reduced-motion behavior; verify widget tests for keyboard traversal and state announcements.
- [ ] 8.4 Verify the blocking onboarding gate integrates with locale switching and the responsive shell at 360, 900 and 1440 px; verify widget tests for the gate at each breakpoint.

## 9. Integration verification

- [ ] 9.1 Add integration tests on Chrome for habit creation, completion and persistence across an app recreation with the same storage; verify the test passes with fakes and no network.
- [ ] 9.2 Add integration tests for interest change re-ranking, article marks and adaptation reset; verify order changes and reset behavior end to end.
- [ ] 9.3 Add integration tests for selected-day propagation into habits, horoscope cache, tarot and dice; verify each tile switches and restores its per-day state.
- [ ] 9.4 Run the manual acceptance script with a real Currents key, the running Java backend and LibreTranslate, including invalid-key, quota, backend-down and translation-fallback states, and record the result in `docs/ai-history.md`.

## 10. Delivery

- [ ] 10.1 Write `README.md` with setup, key acquisition steps (Currents signup), self-hosted LibreTranslate and Java backend startup, run/build commands, architecture, ranking formula, entertainment rules, limitations and verification commands; verify every documented command works from a clean checkout.
- [ ] 10.2 Maintain `docs/ai-history.md` with prompts, decisions, OpenSpec changes and verification runs; verify it covers every group and links the relevant commits.
- [ ] 10.3 Capture screenshots of wide and narrow layouts, loading/empty/error states, tarot and dice actions under `docs/screenshots/`; verify the files are referenced from README.
- [ ] 10.4 Run `flutter analyze`, `flutter test`, the integration suite and `flutter build web`; verify zero analyzer issues, green tests and a successful build, then commit with conventional messages.

## Workflow follow-up
- Archive the change after the review requirements are satisfied.
- Verify the archived specs and tasks.
