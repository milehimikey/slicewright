# Slicewright

Slicewright is a way to build software with agents, on event modeling.
People describe the business as slices of behavior and sign each one.
Agents build exactly what was signed. Tools refuse work that was not
signed, and check afterwards that the code still matches.

**Agents propose. Humans ratify. Machines check.**

The toolset is [`em`](https://github.com/milehimikey/em), a command-line
tool with skills for Claude Code and Codex. Any agent, and any harness
that runs agents, can be used with it.

**Status: early.** The method has been used to build one system twice.
It has not yet been run by a team that did not write it. Evidence is
stated at its exact size wherever it appears.

## Start here

| You have | Go to |
|---|---|
| Thirty minutes | [quickstart/](quickstart/): take one slice through review, sign-off and the build gate, by yourself |
| An hour, and want to understand it | [method/](method/): the whole method, one page per part |
| Slices to hand to agents | [method/build.md](method/build.md), then [method/harness.md](method/harness.md) |
| A team and a month | [playbook/](playbook/): a four-week pilot (being rewritten; read the method first) |
| A skeptical audience | [narrative/](narrative/): the argument, in nine beats |

## The method on one screen

```
model ─▶ specify ─▶ review ─▶ ratify ─▶ build ─▶ merge ─▶ conform ─▶ rule
                     human     human              human               human
```

- **A slice** is one step of the business process. Its document is the
  spec; nothing else sits between it and the code.
- **Two people sign it** before it is built: one that it is understood,
  one that it is to be built. The signature is a hash of the text.
- **One slice is one pull request**, built by an agent from the signed
  document, merged by a person.
- **Conformance** compares merged code with the model on a cadence. An
  agent reports; a person rules.

## What is here

| Directory | What it is | State |
|---|---|---|
| [quickstart/](quickstart/) | One slice through the loop, with a small example model | Current |
| [method/](method/) | The method: lifecycle, modeling, build, harnesses, conformance, roles | Current |
| [playbook/](playbook/) | A four-week team pilot | Written for an earlier version |
| [narrative/](narrative/) | The case for the method, and its evidence | Written for an earlier version |
| [walkthrough/](walkthrough/), [decks/](decks/) | A presenter's script and slides | Out of date; being re-recorded |

Versions, and what "current" was checked against, are in
[VERSIONS.md](VERSIONS.md).

## The tools

- [`em`](https://github.com/milehimikey/em): model, validate, sign,
  plan, record, check. A CLI, an MCP server, and a plugin of skills and
  sub-agents.
- A **harness**, when you are building many slices at once. `em`'s own
  `/em:engagement` skill is the simplest. Any orchestrator that keeps
  `em`'s [harness contract](method/harness.md) will do; percheron, built
  alongside this method, is the worked example and will be linked here
  when it is public.
- [`em-sdd-bridge`](https://github.com/milehimikey/em-sdd-bridge), if you
  already use spec-kit: it hands a ratified slice to spec-kit as the
  spec, and refuses an unratified one.

## The proof

[toolshed](https://github.com/milehimikey/toolshed) is a neighborhood
tool-lending system: 85 slices in eight storylines, 32 of them shipped,
built by agents, most of it under a harness, with one person ratifying
and merging.
Its repository holds the model, every signed slice, the engagement
ledgers and the conformance reports.

## Try it, and say what happened

Do the [quickstart](quickstart/). If something in it does not behave as
written, or the method fails you in an instructive way, open an issue on
this repository. A failure report is worth as much here as a success.
