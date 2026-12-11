---
schemaVersion: 1
pattern: state-change
swimlane: Member → Proposals
status: draft
version: 1
---
# Slice: Propose Book

![Diagram](./propose-book.svg)

<!-- GENERATED:em-slice-story:start — generated from the model by `em slice sync`; do not hand-edit -->
Step 1 of 2 in **Pick the next book** · the story starts here · before [Proposed Books](./proposed-books.md) · State Change
<!-- GENERATED:em-slice-story:end -->

## Intent
A member puts a book forward for the club to read next. Nothing else in the story can
happen until a book has been proposed.

## Trigger & Actor
A `Member`, on the **Proposal Form** screen.

## Command / Input
<!-- GENERATED:em-slice-command:start — generated from the model by `em slice sync`; do not hand-edit -->
**Command:** `Propose Book`

| Field | Type | Required | Rules / Validation |
|-------|------|----------|--------------------|
| memberId | UUID | yes | — |
| title | string | yes | — |
| author | string | yes | — |
<!-- GENERATED:em-slice-command:end -->

## Trigger
**Triggered by:** screen `Proposal Form` @Member

## Event(s) Emitted
<!-- GENERATED:em-slice-event:start — generated from the model by `em slice sync`; do not hand-edit -->
**Event:** `Book Proposed` → context `Proposals`

| Field | Type | Immutable Fact? | Source / Notes |
|-------|------|-----------------|----------------|
| proposalId | UUID | yes | assigned (set by the handler) |
| memberId | UUID | yes | from command `Propose Book`; identity tag |
| title | string | yes | from command `Propose Book` |
| author | string | yes | from command `Propose Book` |
| proposedAt | datetime | yes | assigned (set by the handler) |
<!-- GENERATED:em-slice-event:end -->
**Read by:** `Proposed Books`, in the **Proposed Books** slice.

## Read Model / View
<!-- GENERATED:em-slice-view:start — generated from the model by `em slice sync`; do not hand-edit -->
_This slice has no read model in the model._
<!-- GENERATED:em-slice-view:end -->
- **Consumed by:** not applicable: this slice has no read model.
- **Freshness / consistency expectation:** not applicable.

## Invariants / Business Rules
<!-- GENERATED:em-slice-invariants:start — generated from the model by `em slice sync`; do not hand-edit -->
- **INV-PB-1** — A member cannot propose the same title twice
- **INV-PB-2** — Title and author are both required
<!-- GENERATED:em-slice-invariants:end -->
<!-- elaborate below this list; IDs are declared in the model -->

## Scenarios (Given / When / Then)
### Scenario: Happy path
- **Given:**
  - a member who has not proposed "Middlemarch"
- **When:**
  - `Propose Book` is issued with title "Middlemarch" and author "George Eliot"
- **Then:**
  - `Book Proposed` is recorded with a new `proposalId` and the server's `proposedAt`
  - the proposal appears in **Proposed Books**

### Scenario: Same title twice (INV-PB-1)
- **Given:**
  - `Book Proposed` for this member with title "Middlemarch"
- **When:**
  - `Propose Book` is issued by the same member with title "middlemarch"
- **Then:**
  - rejected: the member has already proposed this title; no event

### Scenario: Missing author (INV-PB-2)
- **Given:**
  - a member with no proposals
- **When:**
  - `Propose Book` is issued with a title and a blank author
- **Then:**
  - rejected: title and author are both required; no event

## Alternate & Error Flows
- Titles are compared without regard to case or surrounding spaces (INV-PB-1).
- A repeated submit of the same proposal is rejected by INV-PB-1, so the command is safe to retry.

## Non-Functional Requirements
- **Security / authz:** any signed-in member; `memberId` comes from the session, not the form.
- **PII & compliance:** none.
- **Performance / SLA:** none.

## Dependencies & Read Models Affected
- **Upstream events this slice relies on:** `Book Proposed` (this slice's own, for INV-PB-1).
- **Downstream read models / slices affected:** `Proposed Books`.

## Open Questions
- [ ] Can two different members propose the same title?
