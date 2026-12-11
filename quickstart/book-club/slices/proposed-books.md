---
schemaVersion: 1
pattern: state-view
swimlane: Member → Proposals
status: draft
version: 1
---
# Slice: Proposed Books

![Diagram](./proposed-books.svg)

<!-- GENERATED:em-slice-story:start — generated from the model by `em slice sync`; do not hand-edit -->
Step 2 of 2 in **Pick the next book** · after [Propose Book](./propose-book.md) · the story ends here · State View
<!-- GENERATED:em-slice-story:end -->

## Intent
Members see every book that has been put forward, so they know what is on the table
before the club chooses.

## Trigger & Actor
A `Member`, opening the **Proposal List** screen.

## Command / Input
<!-- GENERATED:em-slice-command:start — generated from the model by `em slice sync`; do not hand-edit -->
_This slice has no command in the model._
<!-- GENERATED:em-slice-command:end -->

## Trigger
**Triggered by:** not applicable: a state view has no trigger.

## Event(s) Emitted
<!-- GENERATED:em-slice-event:start — generated from the model by `em slice sync`; do not hand-edit -->
_This slice has no event in the model._
<!-- GENERATED:em-slice-event:end -->
**Read by:** not applicable: this slice records no event.

## Read Model / View
<!-- GENERATED:em-slice-view:start — generated from the model by `em slice sync`; do not hand-edit -->
- **View:** `Proposed Books` built from events: "Book Proposed"

| Field | Type | Source / Notes |
|-------|------|----------------|
| proposalId | UUID | from event `Book Proposed` |
| memberId | UUID | from event `Book Proposed` |
| title | string | from event `Book Proposed` |
| author | string | from event `Book Proposed` |
| proposedAt | datetime | from event `Book Proposed` |
<!-- GENERATED:em-slice-view:end -->
- **Consumed by:** screen `Proposal List` @Member
- **Freshness / consistency expectation:** eventual; a new proposal shows within a few seconds.

## Invariants / Business Rules
<!-- GENERATED:em-slice-invariants:start — generated from the model by `em slice sync`; do not hand-edit -->
_No invariants declared in the model._
<!-- GENERATED:em-slice-invariants:end -->
<!-- elaborate below this list; IDs are declared in the model -->

## Scenarios (Given / When / Then)
### Scenario: A proposal is listed
- **Given:**
  - no proposals
- **When:**
  - `Book Proposed` with title "Middlemarch" and author "George Eliot"
- **Then:**
  - **Proposed Books** shows one row with that title, author, member and `proposedAt`

### Scenario: Newest first
- **Given:**
  - `Book Proposed` for "Middlemarch"
- **When:**
  - `Book Proposed` for "Beloved"
- **Then:**
  - **Proposed Books** lists "Beloved" above "Middlemarch"

## Alternate & Error Flows
- No proposals yet: the list is empty, not an error.

## Non-Functional Requirements
- **Security / authz:** any signed-in member.
- **PII & compliance:** none.
- **Performance / SLA:** none.

## Dependencies & Read Models Affected
- **Upstream events this slice relies on:** `Book Proposed`.
- **Downstream read models / slices affected:** none.

## Open Questions
