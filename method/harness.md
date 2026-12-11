# Harnesses

A **harness** is whatever runs the agents: it decides which slice is
worked on next, starts an agent on it, checks the result, and stops for a
person where a person is needed. Slicewright does not require a
particular one. This page says what any harness has to do, what `em`
gives it, and what running one has taught so far.

Three kinds are in use:

- **A lead session.** One agent session that dispatches sub-agents and
  holds the state in its own head. `em`'s `/em:engagement` skill for
  Claude Code is this. Nothing to install beyond the plugin.
- **A ticket queue.** A tracker hands tickets to cloud agents; each
  ticket carries a brief. The tracker is the harness.
- **An orchestrator.** A program that drives the graph of work, running
  agents in worktrees or containers. percheron, written alongside this
  method, is one, and is the example at the end of this page.

## What `em` gives a harness

`em` plans the work and records it. It does not run it.

**One plan to read.** `em engagement plan <model> <slug> --json` is
derived fresh on every run from the model, the slice documents and the
ledger. It lists each slice with its readiness, what it waits on, and its
state. Read it every time you need to decide; do not keep a copy.

A piece of work is **ready** when its slice is not on hold, its state is
`planned`, and everything it depends on is merged.

**One work order per piece.**
`em engagement brief <model> <slug> --slice <key>` is the whole job in
one document: the spec, the rules, the definition of done.

**One place to write.** `em engagement set <model> <slug> <key> --state
<state> --pr <url>` records progress in the ledger, a file in the model's
repository. The states are `planned`, `building`, `validating`, `review`,
`awaiting-merge`, `merged`, `held` and `gap`.

## What a harness must guarantee

1. **One writer.** Only the harness records progress, from one process
   at a time, in the model's repository. A worker reports to the harness
   and never writes the ledger.
2. **One piece of work, one worker, one workspace, one branch, one pull
   request.** A worker gets its own worktree or container, cut from
   `main`. No piece is handed out twice.
3. **Claims are yours.** Which worker holds which piece has to be decided
   in one place at one instant: a lock, a transaction, a ticket's
   assignee. `em`'s store is a file in git, which cannot do that.
4. **You watch for the merge.** `em` never asks a git host anything. When
   a pull request merges, the harness sees it (by polling or a webhook)
   and records `merged`.
5. **Workers never merge, sign, or edit a slice document.** Those belong
   to people.
6. **Pull requests can be found again.** Each one is on the branch
   `impl/<slice-key>` and carries the line
   `Em-Unit: <model-key>:<slice-key>@<repo>` in its body, so the set
   belonging to one slice can be recovered from the git host alone.
7. **The slice is closed.** After the merge, the bindings file is
   checked and `em slice mark-implemented` is run, in the model's
   repository.

The full contract is `em`'s
[harness page](https://github.com/milehimikey/em/blob/main/docs/harness.md).
A minimal loop:

```
loop:
  plan = em engagement plan <model> <slug> --json
  for each piece that is ready and unclaimed:
    claim it
    brief = em engagement brief <model> <slug> --slice <key>
    a worker builds it and opens a pull request
    em engagement set <model> <slug> <key> --state review --pr <url>
  for each pull request seen merged:
    em engagement set <model> <slug> <key> --state merged
  stop when em engagement status says the engagement can be closed
```

## Order the evidence from cheap to costly

Every piece of work passes the same sequence, and each stage only runs
if the one before it passed:

1. **Mechanical checks**, run by the harness and not by the worker that
   wrote the code: the readiness gate, the build, the test suite,
   invariant coverage, the bindings check, and a check that the diff
   stays inside the slice.
2. **A reviewer**, read-only, comparing the code with the slice
   document. Every finding cites a line of the document or a rule of the
   constitution. "No findings" is a valid answer.
3. **A critic**: the same job in a fresh context, on a different model,
   never shown the reviewer's findings.
4. **A person**, who reads the pull request with all of the above
   attached, and merges.

## What running one has taught

These come from building
[toolshed](https://github.com/milehimikey/toolshed) under a harness in
October and November 2026: five runs, 33 slices put through, one
project, one language, one model vendor. The ledgers of those runs are in
that repository's `engagements/` directory; the cost and timing figures
are from the harness's own run records, which are not public yet. That
is a small base, and each lesson below should be read as "this
happened", not "this always happens".

**An independent critic is where the findings came from.** In the first
run, six of nine critic verdicts failed the work. None of the nine
reviewer verdicts did, on the same code. The reviewer ran on the
implementer's model and the critic on a different one. One finding was a
real defect in handling a repeated command. If only one second opinion
can be afforded, it should be the independent one.

**A fault in the pipeline looks exactly like bad work.** In one run a
build cache shared between containers caused lock timeouts. The checks
failed, the implementer was sent back three times with output it could
do nothing about, and two slices used up their rounds. Roughly twenty
dollars of that run's $37.88 went to two faults of this kind. Two things
follow:

- **Run a self-test first.** In any new environment, push one trivial
  piece of work through every kind of step before real work starts.
- **Tell failures the work can fix from failures it cannot.** A
  check that cannot run is the harness's problem and should stop and
  ask at once, not send the worker round again.

**Notice when nothing is changing.** A piece sent back twice with the
same workspace, or failing the same way after a change that touched
nothing the failure names, should go to a person, not round again.

**Give the worker the failure, not the log.** Send a retry the failing
test and the assertion text. The first retry in the first run was
handed the last thirty lines of a fifteen-minute build, which were
shutdown messages, and learned nothing from them.

**A ruling has to reach everyone.** When a person answers a question
mid-run, the answer must reach the reviewer and the critic as well as the
implementer, and be written into the documents. Otherwise the reviewer
fails the work for doing what the person said.

**Queue decisions; do not interrupt for them.** Let agents record the
choices they made with their reasons, and have a person rule on them in
a batch. When the same ruling comes up twice, make it a standing rule
that later work is handed in advance.

**Re-check when `main` moves.** Slices that each pass alone can break
together. Something should run the checks again after merges.

**Verification is the clock.** Agents averaged under a minute and a half
per task. A full test run took far longer, and in one two-hour run the
builds added up to more than three hours of machine time. A cheaper
check before the full suite pays for itself.

**The person's only wait is the merge.** In the run nobody attended,
pull requests waited between two and thirty-nine minutes to be merged,
and nothing else needed a person.

## The example: percheron

percheron is an orchestrator written for this work. A deterministic
controller reads the plan, runs each piece through a pipeline of checks,
agents and human gates, and resumes from its own record. Agents run as
headless Claude Code sessions in worktrees, or in one container per
piece.

It is not public at the time of writing. This section will become a
worked example, with commands, when it is. What it showed on toolshed:

| Run | Where | Merged | Spend | People needed for |
|---|---|---|---|---|
| October, first | laptop | 10 of 11, one correctly held | $32.19 | merges, 2 escalations (both a real design gap) |
| October, rerun | laptop | 5 of 5 | $10.65 | merges |
| November, cloud | one cloud machine | 5 of 5 | $37.88 | merges, 8 escalations (pipeline faults, and one real gap in a document) |
| November, maintenance | one cloud machine | 7 of 7 (3 new slices, 4 revised) | $22.77 | merges, 7 escalations (none a pipeline fault) |
| November, unattended | one cloud machine | 5 of 5 | $12.46 | merges only |

What it does not yet do: it reads the plan slice by slice, so it does
not drive work units across several repositories, it does not use the
brief or the `Em-Unit:` line, and it leaves the closing step to a
person. What those runs did not show: what happens to an unattended run
when something escalates, more than one controller on one engagement,
or any project but this one.

## Choosing

| You have | Use |
|---|---|
| A few slices and Claude Code | No harness. [build.md](build.md), way 1 |
| A storyline, one repository, a person nearby | The lead session, `/em:engagement` |
| Agents your organization already runs from tickets | The brief, and your tracker |
| A whole model, or runs nobody watches | An orchestrator |
