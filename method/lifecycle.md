# The slice lifecycle

A slice is one step of the business process: one command and the event it
records, or one view and the events it reads. Each slice has one document,
`slices/<key>.md`, and that document is the spec. Nothing sits between it
and the code: no generated spec, no plan, no task list that is kept under
version control.

## Four states, two human gates

```
draft ──review──▶ reviewed ──ratify──▶ ready-to-implement ──merge──▶ implemented
        (human)              (human)                        (record)
```

| State | Means | How it gets there |
|---|---|---|
| `draft` | Being written. Free to edit | `em slice new` |
| `reviewed` | People who know the domain agree it says the right thing. Still free to edit | `em slice review <model> <key> --by <name>` |
| `ready-to-implement` | Someone with the authority to commit the team has said "build this". The text is now signed | `em slice ratify <model> <key> --by <name>` |
| `implemented` | A pull request that builds it has merged | `em slice mark-implemented <model> <key> <pr-url>` |

**Review** and **ratify** are different decisions. "We understand this
slice" and "we commit to building it" are often made by different people,
days apart. If one act covers both, whoever ran the review session has
also authorized the build.

**The merge is a record, not a third gate.** The human checkpoint at that
point is the review of the pull request, which has already happened.

The gate itself is one command with an exit code:

```bash
em validate <model> --slice-ready <key>
```

It passes only when the slice is ratified, its questions are answered or
deferred, and its text still matches what was signed. An agent, a CI job
and a harness all run it before starting work.

## Open questions block review

A slice document ends with `## Open Questions`. `em slice review` refuses
a slice with an unanswered one. A question that reaches an implementer
unanswered gets answered by the implementer, silently, in code.

There are two honest ways to close a question: answer it in the document,
or defer it.

```bash
em slice defer <model> <key> "<question>" --until v2 --decision "<what we do for now>"
```

A deferred question is recorded with the decision that stands meanwhile.
When the slice ships, its next version opens as a draft with the question
back at the top.

## What the signature covers

Ratifying records who signed, when, the commit, and a hash of the text
(`ratifiedBy`, `ratifiedOn`, `ratifiedRef`, `ratifiedHash`). After that:

- any edit to the signed text makes the gate fail until a person signs
  again;
- the parts of the document that are generated from the model (the field
  tables, the invariant list) are left out of the hash, so a change to the
  model reaches the document through `em slice sync` without a new
  signature. The model has its own review.

`--by` is a name typed by whoever runs the command. It is a record, not a
permission. Who may approve is decided by your git host: put the
ratifiers in CODEOWNERS for `slices/**` and require their review, and a
sign-off cannot merge without them.

## When to ratify

Ratify at handoff, in a batch. While a storyline is still being shaped,
hold its slices at `reviewed`, where they cost nothing to change. When
the storyline reads right from end to end, ratify all of its slices
together:

```bash
em slice ratify <model> --storyline "<name>" --by <name>
```

## Changing a signed slice

Four routes, by what changed. None removes a human sign-off, and an agent
runs none of them on its own.

| What changed | Command | Cost |
|---|---|---|
| Wording only: intent, actor, dependencies | `em slice amend <model> <key> --by <name>` | One sign-off, in whatever pull request found the gap. Same version |
| Behaviour, and this version has not shipped | `em slice revise <model> <key> --withdraw` | Review and ratify again. Same version |
| Behaviour, and this version has shipped | `em slice revise <model> <key>` | Review and ratify the next version, then build the difference |
| Only the model | `em slice sync <model>` | None |

`em slice amend` refuses when a changed section is behaviour, so the
cheap route cannot be used to slip a rule past review.

## Shipped is a fact about a version

A slice document describes its *next* version. What has shipped is kept
beside it (`shippedVersion`, `implementedIn`). A slice can therefore read
"version 1 shipped, version 2 in draft", which is the normal state of a
slice somebody is still thinking about. `em status` prints it that way.

## Project policy

A project sets its own answers to these in `em-policy.yaml`:

- whether review is a session or the pull request review;
- whether a slice may be ratified in the same pull request as its code
  (allowed by default for internal slices, not for a slice that is a
  public contract, and never inside an engagement);
- which sections count as wording for `amend`;
- how pull requests are merged.

`em status` prints the policy in force.

## What changed, and why

The first version of this method had three states and one gate.

- **A review gate was added.** With one gate, the person facilitating a
  session was also the person authorizing the build.
- **The signature became a hash.** A name and a date did not say *what*
  was signed, and a signed document could drift without anyone noticing.
- **Cheap routes for small changes were added.** When every change to a
  signed slice cost a full review and ratification, the longest wait in
  the whole process was a pull request that fixed a sentence. People
  route around a gate that expensive.
- **Batch ratification was added.** A slice ratified as soon as it was
  written is signed before the rest of its storyline exists, and a later
  slice can still show that it has to change.
- **"Shipped" was separated from "status".** A slice with a known
  follow-up used to read `implemented`, which hid the follow-up.
