# portable-markdown

My CV as docs-as-code: one Markdown source, built in CI into a
[Portable Markdown (PMD)](https://portablemarkdown.com/) file and a PDF
with deterministic line and page breaks.

```
cv/cv.md ──pmd compile──▶ cv.draft.pmd ──pmd check──▶ ──pmd record──▶ cv.pmd ──pmd pdf──▶ cv.pdf
```

- **Source of truth:** [`cv/cv.md`](cv/cv.md). It is plain CommonMark with YAML front matter, which becomes the PMD `%PMD:meta` section.
- **`cv.pmd`:** a single UTF-8 text file that holds the text, the style, the embedded font subsets and a recorded `%PMD:layout` section. Any PMD viewer paints exactly the same pages from it.
- **`cv.pdf`:** rendered from the recorded layout, not re-flowed.

The site version lives at <https://shaposhnikoff.dev/cv/>.

## CI

[`.github/workflows/build.yml`](.github/workflows/build.yml):

1. Builds the `pmd` CLI from [`portable-markdown/pmd-rs`](https://github.com/portable-markdown/pmd-rs) at a **pinned commit** (`PMD_REV`), with the binary cached per revision.
2. Runs `make pdf svg json`: compile → validate → record layout → render.
3. Uploads `cv.pmd`, `cv.pdf`, `cv.json` and per-page SVGs as the `cv` artifact.
4. On a `v*` tag, publishes a GitHub Release with `cv.pdf` and `cv.pmd`.

A pull request that breaks the document (invalid PMD, a glyph missing from the
embedded fonts, a bad link) fails at the `compile` or `check` step.

## Local build

```sh
make tools   # cargo install pmd-cli at the pinned revision (Rust 1.88+)
make         # build/cv.pdf
make svg     # build/svg/*.svg, one per page
make json    # build/cv.json, document structure
make clean
```

## Notes on the format

PMD is a **draft** (0.1, layout proposed for 0.2), so the tool revision is pinned
and bumped deliberately. The built-in style embeds Noto Serif / Noto Sans Mono
subsets for Latin text: characters outside them (for example `→`, `≈` or
Cyrillic) make `pmd compile` fail until a custom style sheet with a wider font is
passed as its third argument.

## Release

```sh
git tag v2026.12 && git push origin v2026.12
```
