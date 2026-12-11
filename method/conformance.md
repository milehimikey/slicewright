# Conformance

Code drifts from the model. Nobody intends it; a fix lands on a Tuesday
and the slice document is not touched. A model that nobody checks against
the code stops being trusted, and then stops being read.

Conformance is the check, and it has two halves that must not be
confused: an agent **gathers evidence and reports**, and a person
**rules**.

## The sweep

On a cadence (weekly is a reasonable start), an agent walks the code
for each slice in scope and compares three things:

| Compared | Finds |
|---|---|
| The model and the code | A slice, element or field that exists in one and not the other |
| The slice document and the code | A rule in the document the code does not enforce, a scenario with no test |
| The slice document and the model | The two disagreeing with each other |

With Claude Code this is `/em:conform`. It writes a report,
`conformance/<date>-report.md`, and the same findings as data,
`conformance/<date>-findings.json`. Each finding is classified (real
drift, a gap in the model, an inconsistency, or an honest "not sure")
and cites the files it is about.

Three properties are deliberate.

- **It is advisory.** Nothing fails a build. A false accusation of drift
  destroys trust in the loop faster than real drift justifies.
- **It proposes and never edits.** The report recommends; nothing in the
  model or the code changes.
- **It is scoped to what changed.** After a first full run, only slices
  whose code changed since the last run are walked. `em conform-scope`
  works out which, and the bindings files ([build.md](build.md)) tell it
  which code belongs to which slice. That is what makes a weekly run
  affordable.

A slice can also be checked before it merges, as a preview that records
nothing: `em slice conform <model> <key> --at <rev> --preview`.

## The ruling

A person reads every finding and decides where the fault is. This is the
question only a person can answer: when code and model disagree, which
one is right?

| The ruling | `--locus` | What follows |
|---|---|---|
| The model is stale; the code is right | `model` | Fix the model, through the normal review |
| The document's wording is stale | `doc` | Amend the wording |
| The spec is right; the code is wrong | `code` | Fix the code |
| Not a real disagreement | `none` | Nothing |

```bash
em conform-supersede <model> <report> --as-of <rev> --findings <ids> --locus <where> --by <name>
```

That records the ruling on the finding, with the name and the date, and
marks the report as ruled on so that nobody later mistakes it for the
current state.

A finding that turns out to be a real open business question goes onto
the diagram as an `issue "…"` and stays visible until somebody answers
it.

## Certification

When the last finding touching a shipped slice has been ruled on, that
version of the slice is **certified**: recorded as checked against the
code at a named commit. Until then `em status` reports it as
`uncertified`. A slice with no findings is certified directly with
`em slice conform <model> <key> --at <rev>`.

When every shipped slice is certified, the model as a whole is marked:

```bash
em state set-conformance <rev> --report <report> --by <name>
```

It refuses while any shipped slice has a finding nobody has ruled on.

So "is this slice done?" has three separate answers, each with a name
and a date behind it:

| Question | Record |
|---|---|
| Was it agreed? | ratified, by whom, what text |
| Was it built? | shipped, in which pull request, which version |
| Does the code still match? | certified, at which commit |

## Who runs it

Somebody owns the cadence: they see that the sweep runs, that findings
get ruled on within a few days, and that the count of unruled findings
does not grow. The generated CI workflow (`em ci init`) can run the sweep
on a schedule; ruling cannot be scheduled.

`em metrics <model> --from <rev>` reports, from git history alone, how
often sweeps ran, how many findings each produced and how many are
unruled.

## How much to trust it

Not yet very much, and the method says so. The sweep is an agent
reading code. Recorded runs so far are few: a first run over 19 slices
that produced ten findings and no false positives, and one on
[toolshed](https://github.com/milehimikey/toolshed) on 2026-11-01 that
produced ten findings, all since ruled on. Those are data points, not a
track record. This is why the sweep advises and a person decides.

## What changed, and why

The first version of this method ended at "run conform and read the
report".

- **Findings became data, and rulings became records.** A report with
  hand-written notes on it could not answer "which findings are still
  open?".
- **Certification was added per slice and per version.** "Last conformed
  in August" said nothing about a slice that changed in September.
- **`locus: code` was added.** Without it, the only recordable outcomes
  were changes to the model, so "the spec was right" had nowhere to go.
- **The sweep was scoped by bindings.** A full walk of every slice on
  every run was too slow to keep to a cadence.
