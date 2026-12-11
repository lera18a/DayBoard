# Spec Delta

## Purpose

Defines how the news feed is ordered for the user: interest matching, learned
adaptation from article marks, transparent per-article reasons, an explanation
of the ranking inputs, recomputation when interests change, and a reset of the
learned adaptation.

## ADDED Requirements

### Requirement: Interest-aware ranking

The application SHALL rank the loaded articles using the selected interests and
SHALL place articles matching those interests above otherwise comparable
articles.

#### Scenario: Matching interest ranks higher

- **WHEN** the user selected Technology and the feed contains a technology article and a sports article with similar recency
- **THEN** the technology article appears above the sports article

#### Scenario: Reason for interest match

- **WHEN** an article is ranked because its category matches a selected interest
- **THEN** the card shows a localized reason naming that interest

### Requirement: Article marks

The application SHALL let the user mark an article as interesting or not
interesting, SHALL persist the mark by article identifier, and SHALL allow
changing or clearing it.

#### Scenario: Mark interesting

- **WHEN** the user marks an article as interesting
- **THEN** the card shows the selected mark and the mark survives a reload

#### Scenario: Change the mark

- **WHEN** the user changes a mark from interesting to not interesting
- **THEN** only the latest mark affects ranking

### Requirement: Adaptation from marks

The application SHALL learn category affinity from article marks so that
categories marked interesting appear more often and categories marked not
interesting appear less often or lower.

#### Scenario: Positive adaptation

- **WHEN** the user marks three sports articles as interesting
- **THEN** subsequent rankings place sports articles higher than before the marks

#### Scenario: Negative adaptation

- **WHEN** the user marks several entertainment articles as not interesting
- **THEN** entertainment articles sink below unmatched categories with similar recency

#### Scenario: Adaptation survives reload

- **WHEN** the user reloads the page after marking articles
- **THEN** the same learned influence is applied to the feed

### Requirement: Per-article explanation

Every ranked article SHALL show at least one localized reason that explains its
position, covering interest match, learned affinity, recency / age or explicit
category dislike.

#### Scenario: Multiple reasons

- **WHEN** an article matches a selected interest and the user has liked that category before
- **THEN** the card lists both reasons

#### Scenario: No interests selected

- **WHEN** the profile has no interests and no marks
- **THEN** each article shows a recency-based reason instead of an empty reason area

### Requirement: Ranking influence panel

The application SHALL provide a panel that explains which data influenced the
current order, including selected interests, learned category counts, recency
and the reset control.

#### Scenario: Open the panel

- **WHEN** the user opens the ranking explanation panel
- **THEN** it lists the active interests, the categories with learned positive and negative counts, and states that recency affects the order

#### Scenario: Panel reflects changes

- **WHEN** the user adds an interest or marks an article
- **THEN** the panel content updates to include the new input

### Requirement: Recompute on interest change

Changing the saved interests SHALL immediately re-rank the existing feed
without a reload.

#### Scenario: Add an interest

- **WHEN** the user adds Science to the interests
- **THEN** science articles move up immediately and the changed positions are indicated

#### Scenario: Remove an interest

- **WHEN** the user removes Technology from the interests
- **THEN** technology articles lose the interest match reason and move down unless another factor keeps them high

### Requirement: Reset adaptation

The application SHALL provide a reset action that asks for confirmation, then
clears learned category weights and article marks while keeping the profile,
interests, cached articles and all non-news data.

#### Scenario: Confirm reset

- **WHEN** the user confirms «Сбросить адаптацию»
- **THEN** learned weights and article marks are cleared and the feed is re-ranked from interests and recency only

#### Scenario: Cancel reset

- **WHEN** the user cancels the reset confirmation
- **THEN** marks and learned weights stay unchanged

#### Scenario: Non-news data is kept

- **WHEN** the adaptation is reset
- **THEN** profile, events, habits and cached feed remain available

### Requirement: Category diversity

The ranking SHALL avoid letting a single category occupy the whole top of the
feed when other categories are available, so the selection remains a mix.

#### Scenario: Dominant category is capped

- **WHEN** one category has the strongest score and the feed contains at least three categories
- **THEN** the first ten ranked articles include at least three distinct categories when available

### Requirement: Deterministic order

For the same articles, profile interests, marks and reference time, the
application SHALL produce the same order.

#### Scenario: Stable ranking

- **WHEN** the ranking runs twice with unchanged inputs
- **THEN** the resulting article order is identical

### Requirement: Top-20 display and paging

The ranked feed SHALL show the first 20 articles initially and SHALL append the
next 20 from the ranked pool when the user scrolls to the end. The scroll-down
arrow SHALL remain until every ranked article is visible.

#### Scenario: First page

- **WHEN** the ranked pool contains more than 20 articles
- **THEN** the tile shows the first 20 and a scroll-down arrow

#### Scenario: Next page

- **WHEN** the user reaches the end of the visible list
- **THEN** the next 20 ranked articles are appended without a network request

#### Scenario: End of the pool

- **WHEN** all ranked articles are visible and the user is at the end
- **THEN** the scroll-down arrow is hidden

### Requirement: Movement indicators

After an interest change, the application SHALL indicate which articles moved
up or down relative to their previous rank.

#### Scenario: Movement after interest change

- **WHEN** adding an interest moves an article from position 2 to position 1
- **THEN** the card shows an upward movement of one position until the next manual refresh

### Requirement: Disliked articles stay in the pool

An article marked as not interesting SHALL remain in the ranked pool with a
lower score and SHALL NOT be deleted.

#### Scenario: Demoted but recoverable

- **WHEN** the user marks an article as not interesting
- **THEN** the article is demoted, the mark can be removed, and no data is deleted
