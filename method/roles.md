# Roles

Roles are jobs, not people. On a small team one person holds several. One
separation is required and one is strongly advised; the rest is yours.

## The people

| Role | Does | Never |
|---|---|---|
| **Domain expert** | Answers the questions in a modeling session. Knows how the business works | — |
| **Facilitator** | Hosts the session and the review walkthrough. Usually works through an agent that asks and types | Ratifies in the session they ran |
| **Reviewer** | Signs that a slice says the right thing (`em slice review --by`) | — |
| **Ratifier** | Signs that a slice is to be built (`em slice ratify --by`). Signs wording amendments. Typically the ratifier plus whoever will own the build | Operates the build of a slice they ratified |
| **Operator** | Starts and watches the build: one session, a lead session, or a harness. Reviews and merges pull requests | Ratifies, amends, or edits a signed slice |
| **Ruler** | Rules on each conformance finding (`em conform-supersede --by`) | — |
| **Cadence owner** | Sees that the conformance sweep runs and that findings get ruled on | — |

**Required: the ratifier is not the operator.** Whoever said "build
this" did not also run the build and approve its result. With that
separation gone, one person both defines correct and declares it met.

**Advised: the facilitator is not the ratifier.** It keeps "we
understood it" and "we commit to it" as two decisions.

A solo developer cannot have either separation. The method still works
as a discipline: the gates force each decision to be made on purpose and
written down. It does not then work as a control, and should not be
described to an auditor as one.

## The agents

| Agent | Does | Never |
|---|---|---|
| **Facilitating agent** | Asks, drafts, renders, validates, keeps the session state | States a fact about the business nobody told it |
| **Implementer** | Builds one slice in its own workspace and opens the pull request | Edits the slice document, the model or another slice. Merges |
| **Validator** | Runs the mechanical checks. Pass or fail per check | Writes code |
| **Reviewer agent** | Reads the code against the slice document. Every finding cites a line | Writes code |
| **Critic** | The reviewer's job again, on a different model, in a fresh context, without seeing the reviewer's findings | Writes code |
| **Lead** | In an engagement, dispatches the four above and records each step | Writes slice code. Ratifies. Merges |
| **Conformance agent** | Gathers evidence, writes the report | Changes the model or the code. Decides |

No agent ever runs a command that takes `--by`. That flag names a
person.

## Who may sign

`--by` is a typed name, so the tool does not know who is at the
keyboard. Authority comes from your git host: list the ratifiers in
CODEOWNERS for `slices/**`, require code-owner review on the main
branch, and a sign-off cannot merge without one of them approving it.
The record in the slice document says who signed; the pull request
approval is the proof.

Where a model has an owning team (`owner` on the model), and another
team's model reads its public events, that other team is put on the
review of any change to the contract between them.

## A small team

Three people cover it:

- one who knows the domain: domain expert, reviewer, ruler;
- one who owns the product decision: ratifier;
- one engineer: facilitator, operator, cadence owner.

## What changed, and why

The first version named four roles: facilitator, ratifier, implementing
agent with its operator, and conform-cadence owner.

- **Reviewer was split from ratifier** when the review gate was added
  ([lifecycle.md](lifecycle.md)).
- **The implementing agent became four agents and a lead** once slices
  were built several at a time. One agent that builds and then judges its
  own work does not find its own mistakes.
- **Ruler was named separately.** Ruling on a finding is a different
  decision from ratifying a slice, and is often made by a different
  person.
