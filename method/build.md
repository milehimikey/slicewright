# Running the build

Once a slice is ratified, building it is agent work from end to end. The
slice document is a complete brief, its invariants and scenarios become
tests, and the pull request review is the human checkpoint. This page is
what has to be true around the agent for that to work. Choosing or
writing the thing that runs the agents is on [harness.md](harness.md).

## Two things, once per project

**A ratified constitution.** The slice says *what* to build. The
constitution says *how things are built here*: language and framework,
where a slice's code lives, which approach each slice pattern uses, the
test command, review norms. It lives in `constitution.md` beside the
model. An agent asks the questions and drafts the answers; it is not in
force until a named person fills in `ratifiedBy:`. An agent that finds no
ratified constitution stops, because otherwise it has just chosen your
stack.

**A foundation pull request.** One pull request, merged before any slice
starts, that puts every event in the model into code along with the
shared shell the constitution names, and nothing else. No handlers, no
projections. `em engagement foundation` checks that it is there.

Skip the foundation and the same thing happens every time: the first
slice ships, the second needs an event the first defined its own way,
and from then on each slice either redefines it or reaches into a
sibling's code to reuse it.

## The rules of one build

These are the heart of the contract an implementing agent follows.
`em contract` prints the whole of it.

1. **Check the gate first.** `em validate <model> --slice-ready <key>`
   must exit 0. If it does not, stop.
2. **One slice document, one pull request.** Never two slices in one
   pull request because they are small or related.
3. **Every pull request is cut from `main` and targets `main`.** Never
   from another slice's branch. The foundation already holds every event,
   so no slice needs another slice's branch to compile.
4. **Stay inside the slice.** Import events, and only events, from where
   the foundation put them. Never edit another slice's code, the model, or
   shared infrastructure.
5. **Never edit the slice document.** It is signed.
6. **A gap is a question, not a decision.** When the document does not
   say, the agent stops that thread, states what is missing and the
   options, and recommends one. Anything a business person could have an
   opinion on is theirs to decide. Private naming and code structure,
   within the constitution, are the agent's.
7. **Never merge.** A person does.

## Done

A slice's pull request is done when all of these hold:

- it cites exactly one slice document;
- every invariant has a test that names its id, checked by
  `em coverage <model> --slice <key> --tests <dir> --strict`;
- every scenario in the document is a passing test, and a rejection
  scenario asserts the reason the document gives;
- the build and the full test suite are green;
- the slice's **bindings file** is written:
  `conformance/bindings/<key>.yaml`, which says which file and identifier
  implements each element and enforces each invariant. The agent that
  wrote the code knows this; nobody will know it as well later.
  `em conform bindings check` verifies it.

The bindings file is what lets a later conformance check look at the
right code quickly ([conformance.md](conformance.md)).

## When the document has a gap

| The gap | What happens |
|---|---|
| Unclear wording, no behaviour at stake | The agent proposes the wording. A person puts it in and signs with `em slice amend`, in the same pull request. The build continues |
| Behaviour, and the build can go on without the answer | A person defers it: `em slice defer … --until v2 --decision "…"`. It reopens when this version ships |
| Behaviour, and the build cannot go on | The slice stops. It is revised, reviewed and ratified again ([lifecycle.md](lifecycle.md)). Other slices carry on |

## The order of work

Order comes from what depends on what, not from left to right on the
timeline. With the foundation in place:

- a **State Change** with nothing upstream can start at once;
- a **State View** can start as soon as its events exist as contracts,
  and is better built after the slices that record them, so its tests use
  real commands;
- an **Automation** or **Translation** goes after the command it
  triggers and the list it reads.

`em engagement plan` works this out and prints it as levels.

## Three ways to run it

Pick by how many slices you are building at once.

### 1. One slice, one session

For a first slice, or a few. Open an agent in the repository and build
the slice: with Claude Code and the `em` plugin, `/em:implement`; with
anything else, hand it `em contract` and
`em export <model> --slice <key>`. You are the reviewer and you merge.
This is what the [quickstart](../quickstart/) does.

### 2. An engagement, led by one session

For a storyline's worth of slices.

```bash
em engagement new <model> <slug> --storyline "<name>" --by <name>
em engagement plan <model> <slug>
```

An **engagement** is a named set of slices with a plan and a ledger. The
ledger is a file in the model's repository recording each slice's state,
branch and pull request. With Claude Code, `/em:engagement` then runs it:
one lead session that writes no code itself and, for each slice,

1. cuts a worktree and a branch from `main`;
2. sends an **implementer** to build the slice and open the pull request;
3. sends a **validator** to run the mechanical checks;
4. sends a **reviewer**, and separately a **critic** on a different
   model that never sees the reviewer's findings;
5. sends findings back to the same implementer, at most twice;
6. hands you the pull request with the evidence.

You merge, in any order. The lead records each step in the ledger.

### 3. A harness of your own

For a whole model, or for agents that run in the cloud, in CI, or from a
ticket queue. `em` plans the work and records it, and something else runs
it. That something is a harness. What it has to do, and what has been
learned running one, is on [harness.md](harness.md).

An agent that cannot run `em` at all (a cloud agent fed by tickets) is
handed a **brief**: `em engagement brief <model> <slug> --slice <key>`
prints a self-contained work order with the spec, the rules and the
definition of done in one document.

## Code in more than one repository

When a model's code is spread over several repositories (a service, a web
client, a mobile client), a file beside the model, `code-map.yaml`, says
which persona's and which context's code lives where. One slice then
becomes one **work unit** per repository it touches, each with its own
branch and pull request, plus a closing step in the model's repository
that records the bindings and marks the slice shipped. A unit never
touches a sibling unit's repository. Each builds against the contract,
not against the other's code.

## What changed, and why

The first version of this method said, in effect, "point the agent at
the slice and let it implement".

- **The foundation was added** after the first pilot, where slices
  built without one redefined each other's events.
- **Stacked pull requests were removed.** Building a slice on top of
  another slice's unmerged branch turned separate slices into one
  landing, with retargeting every time something below it changed.
- **The constitution was added** because an agent given no house rules
  has to invent them, and each agent invents different ones.
- **The critic was added** because a reviewer on the same model as the
  implementer rarely disagreed with it ([harness.md](harness.md) has the
  numbers).
- **The bindings file was added** so that a conformance check can go
  straight to the code for a slice instead of searching for it.
