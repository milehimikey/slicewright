# Versions

This is the one place Slicewright states a version. The [method](method/)
and the [quickstart](quickstart/) name commands and no version numbers, so
a new `em` release changes this file and nothing else, unless a command
itself changed.

| Tool | Version | Checked on |
|---|---|---|
| [`@milehimikey/em`](https://www.npmjs.com/package/@milehimikey/em) | 1.25.0 | 2026-12-10 |

In your own repository, pin `em` once, next to the model:

```bash
echo "1.25.0" > .em-version
```

Every bare `em` command then runs that version, on any machine that has
`em` and `npx`. `em upgrade --apply` moves the pin.

## What "checked" means

Every command in [quickstart/](quickstart/) was run, in order, against the
version above on the date above, on the model in
[quickstart/book-club/](quickstart/book-club/). The output shown there is
the output it printed.

Three things in the quickstart and the method were **not** run for this
check, and are taken from `em`'s own documentation:

- installing the Claude Code plugin (`claude plugin marketplace add`,
  `claude plugin install`);
- an agent building a slice (`/em:implement`, `/em:engagement`);
- a conform run (`/em:conform`) and the rulings that follow it.

The [method](method/) pages also name commands the quickstart does not
use (`em slice amend`, `em slice revise`, `em metrics`,
`em conform-supersede` and others). Their names and arguments are taken
from `em`'s documentation at the version above; they were not each
exercised here.

## Older parts of this repository

These were written against earlier versions and have not been brought up
yet. Each says so at its top.

| Part | Written against |
|---|---|
| [narrative/](narrative/) | em 1.8.0 to 1.9.0 |
| [walkthrough/](walkthrough/) and [decks/](decks/) | em 1.8.0, em-sdd-bridge 0.4.0 |
| [playbook/](playbook/) | em 1.10.0, em-sdd-bridge 0.4.1 |

Where one of them disagrees with the [method](method/), the method is
right.
