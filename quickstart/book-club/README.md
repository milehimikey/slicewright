# Book Club

A book club picks its next read: a member proposes a book, and everyone sees what has been proposed. This is the [Slicewright quickstart](../README.md) example: two slices, both `draft`, one open question.

## Live view
While modeling, run the live view so the team can watch the diagram update:

```bash
em watch book-club.em -o book-club.svg --serve   # re-render + instant push-reload
# then open the URL it prints (http://localhost:5173/?svg=book-club.svg) and share the screen
```

Pan/zoom to navigate the diagram (drag, scroll; **Fit** resets), and click **Review mode** in
the header for a slice-by-slice walkthrough. If a save fails to render, the viewer keeps the
last good diagram and shows an error banner until the next successful load.

Static render: `em render book-club.em -o book-club.svg`

## Patterns legend
- **State Change** — UI → Command → Event
- **State View** — Event(s) → Read Model → UI
- **Automation** — Read Model (slice before) → Processor + Command → Event, together
- **Translation** — External input (or Read Model, slice before) → Translation + Command → Event, together

Between them these are the only legal connections: `ui → command`, `command → event`,
`event → read model`, `read model → ui`, `read model → reaction`, `reaction → command`. A command
never reaches a read model directly — the event goes between them. Every slice is joined up at
both ends: something triggers each command (the screen it's issued from, or the reaction that
triggers it, also in this slice), and every event a command records is read by some read model — so each State
Change slice is paired with the State View slice that projects its event. A read model repeated
along the timeline (`view X again`) shows the same projection at a later point; the instances are
never connected to one another.

## Storylines
<!-- Generated — `em slice index book-club.em` writes one row per storyline between the
     markers (count, implemented, diagram); the canvas is `em render book-club.em --map`. -->
<!-- GENERATED:storylines:start -->
| Storyline | Slices | Implemented | Diagram |
|-----------|--------|-------------|---------|
| Pick the next book | 2 | 0 | [storylines/pick-the-next-book.svg](storylines/pick-the-next-book.svg) |

Canvas: [storylines/map.html](storylines/map.html) (`em render --map`)
<!-- GENERATED:storylines:end -->

## Slices
<!-- The canonical slice index — the ONE place slices are enumerated (the state file
     points here rather than keeping its own copy). Generated — run
     `em slice index book-club.em` to (re)write the table below from the model and its
     slice docs; never hand-edit between the markers. -->
<!-- GENERATED:slices:start -->
### Pick the next book
_2 slices · [diagram](storylines/pick-the-next-book.svg)_

| # | Slice | Pattern | Status | Design doc |
|---|-------|---------|--------|------------|
| 1 | Propose Book | State Change | draft | [slices/propose-book.md](slices/propose-book.md) |
| 2 | Proposed Books | State View | draft | [slices/proposed-books.md](slices/proposed-books.md) |
<!-- GENERATED:slices:end -->

## Status
See [`.event-modeling.md`](.event-modeling.md) for current phase, decisions, and open questions.
