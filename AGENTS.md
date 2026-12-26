# AGENTS.md

Guidance for coding agents that work in this repository.

## What this project is

A Java tutorial and cookbook, built with Astro. Readers run the examples on
their own machine. CI and code execution in the browser are out of scope for
now.

Esteban Murcia is the author. The site design is adapted from Zig Guide Live by
Rajesh Pillai, who is not involved in this project. Keep both facts clear in
`README.md`, `NOTICE.md`, the home page and the site footer.

It needs Java 25 or newer, Maven 3.9 or newer and Node. The Maven examples
download from Maven Central the first time they run.

## Commands

```bash
./scripts/dev.sh                                  # site on http://localhost:4321
./scripts/verify.sh                               # run all code, then build the site
java snippets/<section>/<Name>.java               # run one snippet
node tools/check-ste.mjs web/src/content snippets # writing rules (add --verbose)
```

## Layout

- `web/src/content/docs/<section>/<page>.mdx`: one chapter each. The directory
  is the URL under `/learn/`.
- `web/src/tracks.ts`: the order of tracks and sections. A section that is not
  in this table stops the build.
- `web/src/nav.ts`: the sidebar, the section pages and the pager all read it.
- `snippets/<section>/`: single-file programs.
- `examples/<chapter>/`: projects with more than one file.

## Add or write a chapter

Frontmatter needs `title` and `section`. `order` sorts the chapters inside a
section. `description` and `group` are optional. When you write a page, remove
its TODO line.

A chapter that is not written can name pages on other sites in `readElsewhere`
(`title`, `url`, `site`, `covers`). Open each page before you add it, and check
that the address does not redirect. When you write the chapter, remove the field.

## Add code

For a single file:

1. Add `snippets/<section>/<Name>.java`.
2. Add `<Name>.expected` with the exact output.
3. Show it in the chapter with `<Snippet name="<section>/<Name>" />`.
4. Run `./scripts/verify.sh`.

For a project, add `examples/<chapter>/` with a `check.sh`. The script must exit
with a non-zero status when the project fails. Show its files in the chapter with
`<Source path="examples/<chapter>/<file>" />`.

## Rules for code

- Do not paste a full program into a chapter as a fenced block. Nothing checks
  that block. Use `<Snippet>`.
- Do not print what the machine decides: timestamps, absolute paths, hash codes
  or the order of a directory list. Sort a list before you print it.
- Do not depend on the number of processor cores or on thread timing.
- Protocol code reads from an `InputStream` or a channel, never directly from a
  socket. Then bytes in memory can test it.
- Keep benchmarks out of `verify.sh`. State each number with the machine that
  produced it.

## Writing style

[writing-style.md](writing-style.md) is the voice. Read it before you write
anything a reader sees: chapter prose, code comments and page copy.

The rules below add to it. They win where the two disagree.

- No em dashes or en dashes in prose. Split the sentence, or use a colon, a
  comma or parentheses.
- Do not use: "delve", "dive into", "seamless", "leverage" (as a verb),
  "robust", "powerful", "unlock", "elevate", "supercharge", "landscape",
  "game-changer", "journey", "excited to", or "it is not just X, it is Y".
- Do not open with "In this section we will". State the fact.
- No exclamation marks, no emoji, no rhetorical question as a section opener.
- Say it literally. No idioms, metaphors, irony or understatement. An analogy
  stays only when code on the same page shows it.
- End a section on a fact, not on a clever line.
- Do not describe the page ("the interesting part is", "worth knowing").
- Name the subject when "that", "this" or "which" makes the reader look back.
- Use common words. Explain a technical term the first time a chapter needs it.
- No superlatives without a number.
- "You" is correct for what the reader does.

Many readers learned English as a second language. Each sentence must be clear
on the first read.

The script finds words, not rhythm. Read the page yourself too, and look for:

- a neat closing line in every section
- three short parallel sentences and then a summary
- many sentences that start with "That is" or "This is"
- the same joke or frame in two chapters
- sentences that all have the same length

## Design work

[PRODUCT.md](PRODUCT.md) holds the product facts. The `impeccable` skill is in
`.claude/skills/impeccable/` and `.agents/skills/impeccable/`. Ask the owner
before you add hooks that run its scripts.
