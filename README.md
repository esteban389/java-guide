# Java Guide

A Java tutorial and cookbook. You run every example on your own machine.

## Author

**Esteban Murcia** ([@esteban389](https://github.com/esteban389)) writes and
maintains Java Guide.

## Credits

The site design, the stylesheet, the navigation, the plan of tracks and
chapters, the writing style and the agent rules are adapted from
**[Zig Guide Live](https://www.ziglang.in)**, a guide to the Zig language by
**Rajesh Pillai** ([rajeshpillai/zig-guide](https://github.com/rajeshpillai/zig-guide)).

Rajesh Pillai did not write Java Guide and is not involved in it. Java Guide is
not affiliated with Oracle.

[NOTICE.md](NOTICE.md) lists what was copied and under which terms.

## Status

The index is in place: 317 pages in 47 sections and 10 tracks. The
Resources section has content, and so do the Installation, Building with the JDK
and Dependencies by Hand chapters and the five Maven pages. 35 chapters point to
another site until they are written. The other pages show a TODO message.

The index is the long-term plan. The first release covers:

- Installation
- Building with the JDK
- Dependencies by Hand
- Maven
- Testing with JUnit
- Test Framework (From Scratch)

## Requirements

- Java 25 or newer
- Maven 3.9 or newer, for the Maven examples (they download from Maven Central
  the first time they run)
- Node and npm (tested with Node 24)

## Commands

Start the site on http://localhost:4321:

```bash
./scripts/dev.sh
```

Run all code and build the site:

```bash
./scripts/verify.sh
```

Check the writing rules:

```bash
node tools/check-ste.mjs web/src/content snippets
```

## Layout

| Path | Content |
| --- | --- |
| `web/src/content/docs/` | The chapters, one MDX file each |
| `web/src/tracks.ts` | The order of tracks and sections |
| `snippets/` | Single-file programs, each with its expected output |
| `examples/` | Small projects, each with a `check.sh` |
| `scripts/` | Local scripts |
| `tools/check-ste.mjs` | Writing rules check |

[AGENTS.md](AGENTS.md) explains how to add a chapter or a program.

## Not in scope for now

- CI
- Code execution in the browser

## Trademarks

Oracle, Java, MySQL, and NetSuite are registered trademarks of Oracle and/or its affiliates. Other names may be trademarks of their respective owners.
