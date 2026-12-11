# Spec Delta

## Purpose

Defines the news feed: fetching real articles from Currents API, presenting
title, source, time and link, following the active locale, caching the last
successful feed, and handling loading, empty, unavailable and quota states
without fabricating news.

## ADDED Requirements

### Requirement: Real news feed

The application SHALL load articles from Currents API and SHALL NOT generate,
invent or rewrite news articles.

#### Scenario: Successful load

- **WHEN** the news request succeeds with articles
- **THEN** the tile shows only articles returned by the API, each with title, source and publication time

#### Scenario: No fabricated fallback

- **WHEN** the API fails and no cached feed exists
- **THEN** the tile shows an unavailable state and no article cards

### Requirement: Article card content

Each news card SHALL show the article title, the source, a publication time and
a link to the original article, and SHALL open the link in a new browser tab.

#### Scenario: Open original article

- **WHEN** the user activates an article link
- **THEN** the original publisher page opens in a new tab and the dashboard stays open

#### Scenario: Missing optional fields

- **WHEN** the API returns an article without an image or description
- **THEN** the card still renders title, source, time and link without blank placeholders

### Requirement: Locale-aware feed

The application SHALL request news in the active locale and SHALL keep separate
cached feeds for Russian and English.

#### Scenario: Switch locale

- **WHEN** the user switches the locale from ru to en
- **THEN** the feed requests English articles and does not show the Russian cache as the current result

#### Scenario: Return to previous locale

- **WHEN** the user switches back to Russian after a successful Russian load
- **THEN** the cached Russian feed is shown immediately while a refresh may run

### Requirement: Loading state

While the first request for the active locale is in progress, the news tile
SHALL show a loading placeholder instead of an empty list.

#### Scenario: First load

- **WHEN** the news tile opens and no cached feed exists
- **THEN** skeleton cards are visible until the request finishes

### Requirement: Source unavailable

When Currents API is unreachable or returns a server error, the news tile SHALL
show a localized unavailable message and a retry control.

#### Scenario: Network failure

- **WHEN** the request fails because of network or CORS error
- **THEN** the tile shows the unavailable message and a retry button

#### Scenario: Retry succeeds

- **WHEN** the user retries after a failure and the request now succeeds
- **THEN** the error is replaced by the loaded feed

### Requirement: Quota and credential errors

The application SHALL distinguish missing or invalid credentials from exhausted
daily quota and SHALL show a specific localized explanation for each.

#### Scenario: Invalid key

- **WHEN** Currents API returns 401
- **THEN** the tile explains that the news API key is missing or invalid and references README setup

#### Scenario: Quota exhausted

- **WHEN** Currents API returns 429
- **THEN** the tile explains that the daily news limit is reached and shows cached articles if available

### Requirement: Cached feed

The application SHALL cache the last successful feed per locale together with
its fetch time and SHALL show it after a reload or while the source is
unavailable, clearly marked with the cache time.

#### Scenario: Reload shows cached feed

- **WHEN** the user reloads the page after a successful load
- **THEN** the previous articles appear immediately with their cache timestamp

#### Scenario: Offline with cache

- **WHEN** the source is unavailable and a cached feed exists
- **THEN** the cached articles remain visible with a notice that they are saved results

### Requirement: Empty result

When the API responds successfully with no articles, the tile SHALL show an
empty state with a refresh action.

#### Scenario: Zero articles

- **WHEN** the response contains an empty news list
- **THEN** the tile explains that no articles were found and offers refresh

### Requirement: Cache refresh

The application SHALL refresh the feed on initial load and on explicit user
refresh without issuing a request on every widget rebuild.

#### Scenario: Explicit refresh

- **WHEN** the user presses refresh
- **THEN** exactly one new API request is made for the active locale and the result replaces the cache on success

### Requirement: Automatic refresh after TTL

The application SHALL show a fresh cached feed without a request and SHALL
refresh in the background when the cached feed is older than 15 minutes.

#### Scenario: Fresh cache

- **WHEN** the cached feed was fetched less than 15 minutes ago
- **THEN** the tile shows it and makes no API request

#### Scenario: Stale cache

- **WHEN** the cached feed is older than 15 minutes
- **THEN** the tile shows the cached articles and refreshes in the background while keeping the list visible

### Requirement: Scrollable feed presentation

The news tile SHALL show the loaded articles in a fixed-height scrollable area
and SHALL display a scroll-down arrow while more articles remain below; the
arrow SHALL disappear at the end of the list.

#### Scenario: More content below

- **WHEN** the loaded feed is taller than the visible news area
- **THEN** a scroll-down arrow is visible and scrolls the list to the end when activated

#### Scenario: End of list

- **WHEN** the user reaches the last article
- **THEN** the scroll-down arrow is hidden

### Requirement: Missing API key setup

When no Currents key is configured, the tile SHALL show a setup state with the
run command and a working README link, and SHALL not call the API.

#### Scenario: No key

- **WHEN** the application starts without `CURRENTS_API_KEY`
- **THEN** the news tile shows the setup instructions, a README action and no request is made

#### Scenario: README action

- **WHEN** the user activates the README action
- **THEN** the built application opens its README page in a new browser tab
