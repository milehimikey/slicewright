# The method

Slicewright is a way to build software with agents in which every
decision about what the software does is made by a person, on the record,
before any code exists. This directory states the method. It names `em`
commands and no version numbers; the version is in
[VERSIONS.md](../VERSIONS.md).

## The rule

**Agents propose. Humans ratify. Machines check.**

- An agent may draft anything: a model, a slice, code, a conformance
  report.
- Nothing an agent drafts counts until a named person signs it.
- Whatever can be checked without judgment is checked by a tool, and the
  tool refuses work that was not signed.

## The loop

```
model ─▶ specify ─▶ review ─▶ ratify ─▶ build ─▶ merge ─▶ conform ─▶ rule
  ▲                   human     human              human               human
  └──────────────────────── a finding changes the model ◀───────────────┘
```

1. **Model.** People who know the business describe it as a timeline of
   events, commands and views, cut into storylines and slices. An agent
   facilitates and types. [modeling.md](modeling.md)
2. **Specify.** Each slice gets a document: field contracts, invariants,
   scenarios, open questions. That document is the spec.
   [lifecycle.md](lifecycle.md)
3. **Review, then ratify.** Two sign-offs by named people. The first says
   the slice is understood, the second says build it.
   [lifecycle.md](lifecycle.md)
4. **Build.** An agent builds one slice in one pull request, from the
   signed document and nothing else. Many slices run side by side under a
   harness. [build.md](build.md), [harness.md](harness.md)
5. **Merge.** A person reviews the pull request and merges it.
6. **Conform and rule.** On a cadence, an agent compares the merged code
   with the model. A person rules on every disagreement.
   [conformance.md](conformance.md)

Who does each part is in [roles.md](roles.md).

## What is fixed and what is yours

The method fixes four things:

- a slice is not built before it is ratified;
- an agent never signs, and never edits what was signed;
- one slice is one pull request, merged by a person;
- a disagreement between code and model is ruled on by a person.

Everything else is yours to choose: the stack, the agent, the harness,
how many slices run at once, whether review happens in a meeting or in a
pull request, whether the spec and the code share one pull request. The
places where `em` lets a project set its own policy are named on each
page.

## Where this comes from

The method was first written down in August 2026 and has been changed by
use since, mostly by building
[toolshed](https://github.com/milehimikey/toolshed) twice: once by one
operator, once by teams of agents under a harness. The pages here reflect
what held up and what did not. Where the first version of the method got
something wrong, the page ends with a short "what changed, and why". The
evidence is listed in
[narrative/09](../narrative/09-early-credible-tryable.md); that page has
not yet been brought up to date and says so.

## Pages

| Page | Read it when |
|---|---|
| [lifecycle.md](lifecycle.md) | You want to know what state a slice is in and how it moves |
| [modeling.md](modeling.md) | You are about to run a modeling session |
| [build.md](build.md) | You are about to hand slices to agents |
| [harness.md](harness.md) | You are choosing or writing the thing that runs the agents |
| [conformance.md](conformance.md) | Code has merged and you want to know it still matches |
| [roles.md](roles.md) | You are deciding who does what |

New here? Do the [quickstart](../quickstart/) first. It takes one slice
through steps 2 to 5 in half an hour.
