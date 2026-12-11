# Quickstart: one slice through the whole loop

About thirty minutes, one person, no team needed. You take a small event
model that is already written and do the parts of Slicewright that only a
person can do: review a slice, answer its open question, sign it off, and
watch the tool refuse work that was not signed. Then you hand the slice to
an agent.

You need Node 18 or later and git. An agent (Claude Code or another) is
needed only for step 7. The version this was checked against is in
[VERSIONS.md](../VERSIONS.md).

If you have never seen an event model,
[narrative/03](../narrative/03-describe-the-business-process.md) explains
the notation in ten minutes, and `em`'s own
[tutorial](https://github.com/milehimikey/em/blob/main/docs/tutorial.md)
has you type one from an empty file.

## 1. Set up

```bash
npm install -g @milehimikey/em
git clone https://github.com/milehimikey/slicewright
cp -R slicewright/quickstart/book-club my-book-club
cd my-book-club
git init -b main && git add -A && git commit -m "Book Club: model and two draft slices"
```

The model has to be in a git repository of its own: a sign-off records the
commit it signed.

## 2. Look at the model

[`book-club.em`](book-club/book-club.em) is the whole model, about forty
lines. A book club picks its next read: a member proposes a book, and
everyone sees what has been proposed. That is one storyline of two slices.

```bash
em watch book-club.em --serve
```

Open the URL it prints. Each column is a slice. **Propose Book** is a
State Change: a screen, a command, the event it records. **Proposed
Books** is a State View: the event feeds a read model, which feeds a
screen. Stop the watcher with ctrl-c when you have looked.

Each slice has a document under [`slices/`](book-club/slices/). Read
[`slices/propose-book.md`](book-club/slices/propose-book.md) now. It is
the spec an agent will build from: the command's fields, the event's
fields, two invariants (`INV-PB-1`, `INV-PB-2`), three scenarios, and one
open question at the bottom.

## 3. Check the model

```bash
em validate book-club.em
```

```
ok — no issues
```

`em validate` checks structure: every event is read by something, every
field a view shows comes from an event, time runs left to right.

```bash
em validate book-club.em --shape
```

The last line reads `ok — no shape findings`. The shape checks look at how
the story is cut into slices. A real model usually has findings here, and
each one is either fixed or accepted with a written reason before the
slices are specified.

## 4. Ask whether the slice can be built

```bash
em validate book-club.em --slice-ready propose-book
```

```
  warn :8 slice "propose-book" is status: draft, not ready-to-implement
  warn :8 slice "propose-book" has 1 of 1 Open Question(s) unchecked
slice "propose-book" is NOT ready-to-implement — blocked by: slice-ready-status-not-ready, slice-ready-open-questions-unchecked
```

The command exits 1. This is the gate an agent, a CI job or a harness
runs before it starts work, and it has two complaints: nobody has signed
the slice, and a question is still open.

## 5. Review it

A review is a person who knows the domain reading the slice and agreeing
that it says the right thing. Try to record one:

```bash
em slice review book-club.em propose-book --by "Your Name"
```

```
em slice review: slices/propose-book.md: 1 unchecked Open Questions item(s) — first: "Can two different members propose the same title?". Resolve or defer them (`em slice defer`), or pass --allow-open to record a deliberately partial walk
```

A question nobody answered is a decision the implementer would make
silently. You are the domain expert here, so decide. Say the answer is
"yes for now, look again later":

```bash
em slice defer book-club.em propose-book \
  "Can two different members propose the same title?" \
  --until v2 --decision "Yes in v1: the rule is per member."
git commit -am "propose-book: defer the shared-title question to v2"
```

The question is now recorded in the document with your decision, and
deferred to the slice's next version. Review both slices:

```bash
em slice review book-club.em propose-book proposed-books --by "Your Name"
git commit -am "slices reviewed"
```

```
reviewed: slices/propose-book.md (reviewedBy: Your Name, reviewedOn: 2026-12-10)
reviewed: slices/proposed-books.md (reviewedBy: Your Name, reviewedOn: 2026-12-10)
```

## 6. Ratify it

Review says "this is understood". Ratification says "build this". They
are separate sign-offs because on a team they are often different people
on different days. Ratify the whole storyline at once:

```bash
em slice ratify book-club.em --storyline "Pick the next book" --by "Your Name"
git commit -am "slices ratified"
```

Open `slices/propose-book.md` again. Its frontmatter now carries the
signature:

```yaml
status: ready-to-implement
ratifiedBy: Your Name
ratifiedOn: 2026-12-10
ratifiedRef: 6a6311ffe67bcb540f96548c0afb7656c8f3771a
ratifiedHash: sha256:4fb9035765d9f34aa95232ba7ee1d6e0f5aef61cc9c6ba81180cef3c66fe28ea
```

`ratifiedRef` is the commit and `ratifiedHash` is a hash of the text you
signed; yours will differ. Ask the gate again:

```bash
em validate book-club.em --slice-ready propose-book
```

```
slice "propose-book" is ready-to-implement
```

Now see what the signature protects. Change the spec without signing:

```bash
echo "One more rule nobody agreed to." >> slices/propose-book.md
em validate book-club.em --slice-ready propose-book
```

```
  error:8 slice "propose-book"'s doc slices/propose-book.md was edited after ratification (body no longer matches ratifiedHash) — revert, re-sign a prose-only change in place (`em slice amend --by`), or re-ratify the new content
slice "propose-book" is NOT ready-to-implement — blocked by: slice-ready-body-changed-since-ratification
```

Nothing an agent writes into a signed slice gets built unless a person
signs again. Put it back:

```bash
git checkout slices/propose-book.md
```

## 7. Hand it to an agent

Two things are decided once per project before the first slice is built,
and an agent will stop and ask for them if they are missing:

- **The constitution**, [`constitution.md`](book-club/constitution.md):
  the stack, the code layout, the test command. The agent asks the
  questions and drafts the answers; you fill in `ratifiedBy:` when you
  agree with it.
- **The foundation**: one pull request that puts every event in the model
  into code, and nothing else, so that no slice has to reach into another
  slice to find an event.

Then, with Claude Code, install the `em` plugin at the version in
[VERSIONS.md](../VERSIONS.md) (the two commands are in `em`'s
[AI workflow guide](https://github.com/milehimikey/em/blob/main/docs/ai-workflow.md#claude-code))
and run `/em:implement`, naming the `propose-book` slice.

With any other agent, give it the contract and the slice:

```bash
em contract                      # the rules an implementing agent follows
em export book-club.em --slice propose-book    # the slice, as JSON
```

The contract tells the agent to run the gate from step 4 first, to write
a test that cites each invariant by id, to stop and ask when the spec has
a gap, and never to edit the slice document.

This step was not run when the quickstart was checked; see
[VERSIONS.md](../VERSIONS.md). The rest of this page does not depend on
it: you can carry on with a made-up pull request URL to see the records.

## 8. Record that it shipped

You review the pull request and merge it. Then:

```bash
em slice mark-implemented book-club.em propose-book https://github.com/you/my-book-club/pull/1
```

```
marked implemented: slices/propose-book.md (implementedIn: https://github.com/you/my-book-club/pull/1)

opened draft v2: slices/propose-book.md — v1 stays shipped
  shipped:  v1 (implementedIn: https://github.com/you/my-book-club/pull/1)
  status:   draft v2 — the NEXT version, opened because 1 question(s) were deferred to it
  reopened questions:
    - Can two different members propose the same title?
```

Version 1 is recorded as shipped. The question you deferred in step 5 has
come back as an open draft of version 2, so it cannot be forgotten.

```bash
em status book-club.em
```

The first line is the state of the whole model:

```
0/2 implemented (+1 shipped, next draft open) · invariants not checked (pass --tests <dir>) · 0 open issues, 1 unchecked open question · never conformed
```

## What you just did

- A slice could not be built until a named person reviewed it and a named
  person ratified it.
- An open question had to be answered or deferred, in writing, before the
  review.
- The signed text could not be changed without a new signature.
- Shipping was recorded against a version, and deferred work reopened by
  itself.

The step the quickstart leaves out is **conformance**: on a cadence, an
agent compares the merged code with the model and reports where they
disagree, and a person rules on each finding. See
[method/conformance.md](../method/conformance.md).

## Next

- [method/](../method/): the whole method, one page per part.
- [method/build.md](../method/build.md): building many slices at once,
  with a harness.
- [toolshed](https://github.com/milehimikey/toolshed): a real model of 85
  slices built this way.
