# Notices

Java Guide is by Esteban Murcia. This file lists the work of other people
that it contains.

## Zig Guide Live

- Author: Rajesh Pillai
- Site: https://www.ziglang.in
- Source: https://github.com/rajeshpillai/zig-guide
- Copied at commit `3ec3c414cc3172ee03048c0fec78800205c21407`

The upstream README states the license as "MIT". The repository had no
`LICENSE` file at that commit, so there is no copyright notice to reproduce.
Ask the author to add one before you publish this project.

Copied without changes:

- `web/src/scripts/` (search, theme, nav-state, copy-code)
- `web/src/pages/search-index.json.ts`

Adapted:

- `web/src/styles/global.css` and `web/src/scripts/palette.ts`: the palette
  "zig" is renamed to "amber", and a "Javadoc" palette is added
- `web/src/layouts/Base.astro`, `web/src/nav.ts`, `web/src/components/Snippet.astro`
- the pages under `web/src/pages/`
- `writing-style.md` (from `rajesh-writing-style.md`)
- `AGENTS.md` and `PRODUCT.md`
- `tools/check-ste.mjs`

## Fonts

The fonts in `web/public/fonts/` use the SIL Open Font License. The license
files are beside the fonts.

## impeccable skill

`.claude/skills/impeccable/` and `.agents/skills/impeccable/` are a third-party
design skill (https://impeccable.style), copied from the upstream repository.
Its `SKILL.md` states Apache 2.0. A copy of that license is in `LICENSE.txt` in
each skill directory.

One change: the `allowed-tools` list was removed from each `SKILL.md`. An agent
must ask before it runs the scripts of the skill. The upstream hook file
`.codex/hooks.json`, which runs one of those scripts after each edit, was not
copied.
