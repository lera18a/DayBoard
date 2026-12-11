# Tasks

## 1. Foundation

- [x] 1.1 Add `flutter_bloc`, `dio`, `shared_preferences`, `flutter_localizations`, `intl` and `fpdart` to `pubspec.yaml`; verify `flutter pub get` and `flutter analyze` succeed.
- [x] 1.2 Set up `l10n.yaml`, `app_ru.arb`, `app_en.arb` and `context.l10n`; verify `flutter gen-l10n` generates both locales and a widget test resolves several keys in ru and en.
- [x] 1.3 Add TikTok Sans variable TTF and its OFL license under `assets/fonts`, register the family and the license; verify a widget test renders the family and `flutter analyze` is clean.
- [x] 1.4 Implement theme tokens (white, purple, soft pink, gray-black plus derived border, muted and status colors) and Material theme mapping; verify contrast unit tests for all text token pairs pass WCAG AA.
- [x] 1.5 Implement `DateOnly`, `AppFailure` with `AppFailureL10n` in the same file, a clock abstraction, stable hash and the `KeyValueStore` interface with a shared_preferences implementation; verify unit tests for date round-trips, failure localization and corrupt-value fallback.
- [x] 1.6 Implement runtime config for `CURRENTS_API_KEY` and `VEDIKA_API_KEY` via `--dart-define`, endpoint constants, a Dio factory and HTTP-to-`AppFailure` mapping; verify unit tests cover network, 401, 402, 429, 5xx and empty responses.

## 2. Profile

- [x] 2.1 Implement profile domain: optional display name, interest catalog mapped to Currents categories with three defaults, birth-date validation, completed-age calculation and western zodiac calculation; verify unit tests for leap dates, future dates, age before/on/after birthday, name length, default interests and all sign boundaries.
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

- [ ] 5.1 Implement the Currents API client and article DTO mapping: two-request strategy (interest categories + baseline), merge and dedupe by id and URL; verify unit tests with a fake HTTP adapter for success, partial failure, 401, 429, 5xx and empty list.
- [ ] 5.2 Implement the locale-keyed news cache with fetch timestamp and cached-feed fallback; verify unit tests for separate ru/en caches, round-trip, expiry metadata and corrupt cache recovery.
- [ ] 5.3 Implement `NewsBloc` with cache-first load, manual refresh, loading/empty/error states, quota and invalid-key messages; verify bloc tests for every state and for exactly one request per refresh per source.
- [ ] 5.4 Build the news tile cards with title, source, publication time, description when present and an external link opened with `noopener`; verify widget tests for complete and partially filled articles.
- [ ] 5.5 Build skeleton, empty, unavailable, quota, invalid-key and cached-feed states with retry; verify widget tests for each state and for the cache timestamp notice.
- [ ] 5.6 Verify locale switching requests the other language and shows its own cache; verify a widget/bloc test that switches ru → en → ru.

## 6. Personalization

- [ ] 6.1 Implement the pure `NewsRanker`: interest score, category affinity, direct mark adjustment, recency score, diversity cap, deterministic tie-break and reason generation; verify unit tests for each factor, the diversity cap and stable ordering.
- [ ] 6.2 Implement the influence summary (active interests, positive/negative category counts, recency window, reset availability) as part of the ranker output; verify unit tests for summary accuracy and at least one reason per article.
- [ ] 6.3 Implement mark persistence by article id (interesting / not interesting / clear) and derived category weights; verify unit tests for adaptation in both directions, change of mark and reload.
- [ ] 6.4 Integrate ranking into `NewsBloc`, recompute on interest change without a reload and track rank movement; verify bloc and widget tests for add/remove interest, movement indicators and updated reasons.
- [ ] 6.5 Implement the influence panel and reset-adaptation confirmation; verify widget tests for panel contents, cancel leaves data, confirm clears marks and weights while keeping profile, events, habits and cached articles.

## 7. Entertainment

- [ ] 7.1 Implement the Vedika client for `/v2/daily/horoscope/{sign}` with date, lang, bearer auth, production/sandbox base selection and error mapping; verify unit tests for request parameters, ru/en lang, 401, 402, 429 and network failure.
- [ ] 7.2 Implement horoscope caching per sign/date/lang with in-flight de-duplication and manual retry; verify bloc tests that a repeated selection makes no second request and that a new date does.
- [ ] 7.3 Implement the local affirmation catalog for ru/en with deterministic date+sign selection; verify unit tests for stability within a day, change across days and both locales.
- [ ] 7.4 Implement the 22-card tarot deck with localized names and meanings, per-date current result, re-draw confirmation logic and last-10 history; verify unit tests for draw, replace, cancel and history order.
- [ ] 7.5 Implement the dice roll with per-date current value, re-roll confirmation logic and last-10 history; verify unit tests for range 1..6, replace, cancel and history order.
- [ ] 7.6 Build the entertainment tile: horoscope card with demo badge and selected-date note, affirmation card, face-down tarot fan and flip, dice roll animation, rules dialog and visible entertainment disclaimer; verify widget tests for initial hidden state, reveal after action, rules content and disclaimer.
- [ ] 7.7 Verify date switching, locale switching and reload restore the horoscope, tarot and dice for the selected day; verify a widget test that toggles between two dates and recreates the app.

## 8. Dashboard shell

- [ ] 8.1 Compose the dashboard page with tile order profile → calendar → habits → entertainment → news and the 12-column / 2-column / 1-column grid; verify widget tests at 360, 900 and 1440 px for ordering and overflow.
- [ ] 8.2 Add the ru/en settings control with persistence and localized date/number formatting; verify a widget test that switches locale, checks formatted output and restores the locale after recreation.
- [ ] 8.3 Apply shared loading, empty and error widgets consistently and add focus order, semantic labels and reduced-motion behavior; verify widget tests for keyboard traversal and state announcements.
- [ ] 8.4 Verify the blocking onboarding gate integrates with locale switching and the responsive shell at 360, 900 and 1440 px; verify widget tests for the gate at each breakpoint.

## 9. Integration verification

- [ ] 9.1 Add integration tests on Chrome for habit creation, completion and persistence across an app recreation with the same storage; verify the test passes with fakes and no network.
- [ ] 9.2 Add integration tests for interest change re-ranking, article marks and adaptation reset; verify order changes and reset behavior end to end.
- [ ] 9.3 Add integration tests for selected-day propagation into habits, horoscope cache, tarot and dice; verify each tile switches and restores its per-day state.
- [ ] 9.4 Run the manual acceptance script with real Currents and Vedika keys, including invalid-key and quota error states, and record the result in `docs/ai-history.md`.

## 10. Delivery

- [ ] 10.1 Write `README.md` with setup, key acquisition steps (Currents signup, Vedika trial and key), run/build commands, architecture, ranking formula, entertainment rules, limitations and verification commands; verify every documented command works from a clean checkout.
- [ ] 10.2 Maintain `docs/ai-history.md` with prompts, decisions, OpenSpec changes and verification runs; verify it covers every group and links the relevant commits.
- [ ] 10.3 Capture screenshots of wide and narrow layouts, loading/empty/error states, tarot and dice actions under `docs/screenshots/`; verify the files are referenced from README.
- [ ] 10.4 Run `flutter analyze`, `flutter test`, the integration suite and `flutter build web`; verify zero analyzer issues, green tests and a successful build, then commit with conventional messages.

## Workflow follow-up
- Archive the change after the review requirements are satisfied.
- Verify the archived specs and tasks.
