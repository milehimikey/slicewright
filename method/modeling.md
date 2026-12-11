# Modeling

The model is where the business is decided. It is a timeline of what
happens, written in a small text language (`<model>.em`), drawn as a
diagram, and cut into slices. The notation itself (events, commands,
views, the four slice patterns) is taught in
[narrative/03](../narrative/03-describe-the-business-process.md) and in
`em`'s
[tutorial](https://github.com/milehimikey/em/blob/main/docs/tutorial.md).
This page is about how a model gets made well.

## Who is in the room

The knowledge being modeled is in people's heads, so people have to be
there: someone who knows the business, someone who will own the build.
An agent runs the session. It asks the questions, types the model, keeps
the diagram on a shared screen current, and records each decision with
the name of the person who made it. It does not supply facts about your
business. Anything nobody in the room can answer is parked as a visible
open question, never guessed.

With Claude Code, the session is `/em:discover` followed by `/em:design`.
State is kept in `.event-modeling.md` beside the model, so a session can
stop and be picked up later.

## Tell a story, not a schema

A model drafted from a specification tends to come out as one block per
entity: create, update, archive, with a view trailing each. That is a
database schema laid on a timeline, and nobody can read a business
process from it.

Model the journey instead.

- **One storyline per process, start to finish.** The main storyline is
  the end-to-end path that ends in the outcome the business wants.
  Returning, cancelling and cleaning up are secondary storylines. A
  `storyline "Name" { … }` block names the slices of one story.
- **Start from walkthroughs.** If a requirements document exists, its
  user journeys are where the story is. Its endpoint tables and data
  model are read last, only for what no journey touches.
- **Name commands by intent.** "Propose Book", not "Create Proposal".
  When a rule applies only "if this field is set", the command is two
  intents and should be two commands.
- **A view answers one question.** Add a view only when no existing view
  answers the question being asked.
- **Show the view right after the write.** The screen a person sees next
  goes in the next slice, not at the end of a run of commands. Use
  `view X again` each time something changes it.
- **Two outcomes are two events of one slice.** A payment that can
  succeed or fail is one slice recording one of two events
  (`event A | B`), not two slices.
- **An automation clears its own list.** A processor works from a to-do
  list view. The event that finishes the work must be read back by that
  same list, or the processor picks the item up again.

## From a document

Handed a PRD or an API specification, an agent left alone copies its
shape. `em`'s discover skill has a path for this: it pulls out the
walkthroughs first, splits the document into single statements, sorts
each one (business fact, rule, intent, implementation detail,
non-functional requirement, question), rewrites implementation detail
into business language, and turns anything it is unsure of into a
question for you. Technology choices and non-functional requirements go
to the constitution ([build.md](build.md)), not the model.

## Three checks before slices are specified

1. **Structure.** `em validate <model>` checks that every event is read
   by something, every field a view shows has a source, and time runs
   left to right. Errors must be fixed.
2. **Shape.** `em validate <model> --shape` checks how the story is cut:
   a command repeated across slices, a write whose reader is far away, a
   timeline grouped by entity, a storyline that reads another without
   saying it comes after it. The model phase ends when every shape
   finding is either fixed or accepted.
3. **Open issues.** An unanswered question can be pinned to any element
   with `issue "…"`. It shows red on the diagram and
   `em validate --list-issues` lists them all.

## Accepting a finding

A shape finding is advice. Sometimes the model is right and the finding
does not apply: one entity that really is plain create, rename and
retire. Accept it in writing, in the Decisions log of
`.event-modeling.md`:

```
- 2026-10-18: shape-accepted: timeline-entity-clustered create-class rename-class retire-class — one entity, CRUD on purpose
```

`em validate` reads the log and stops reporting that finding. The
acceptance is a dated decision in the repository that a reviewer can
disagree with.

## The Decisions log

Every choice made in a session goes in the Decisions log as a dated
line, with who made it and why. It does three jobs:

- it stops a settled question being argued again next session;
- `em changelog` reads it, so the business can see what was decided;
- an agent that hits the same question later finds the answer there
  instead of interrupting a person.

## Then specify the slices

Each slice gets its document (`em slice new`). The field tables and the
invariant list are generated from the model and kept current by
`em slice sync`. People answer and the agent drafts the rest: intent,
scenarios in Given / When / Then, error flows, open questions. From
there the slice follows [the lifecycle](lifecycle.md).

## More than one model

A large system is several models, one per team or per service that ships
by itself. Where one model reads another's event, the producer marks the
event `public`, `em` generates a contract file from it, and the
consuming team is put on the review of any change to that contract. A
session never edits another team's model to make its own work; it
records a change request in its own Decisions log and the other team
decides.

## What changed, and why

- **Storylines were added.** Early models were a flat list of slices in
  file order. A large one was hard to read as a process, and agents
  given a specification produced a block of CRUD per entity.
- **The shape checks were added.** Structure checks pass on a model that
  is structurally valid and tells no story.
- **Accepted findings moved into the Decisions log.** A warning that is
  expected and never goes away trains everyone to ignore warnings.
