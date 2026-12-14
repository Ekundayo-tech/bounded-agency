# Proposal PDF build

This folder builds the PDF edition of the research proposal from its Markdown source:

`docs/research-proposal.md` → `docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf`

It is documentation tooling only. The repository contains no research or implementation code.

## Requirements

- [pandoc](https://pandoc.org) 3.x
- Node.js 18 or later, used through `npx` to run [Mermaid CLI](https://github.com/mermaid-js/mermaid-cli) 12.2.0
- Google Chrome or Chromium, used both to render the diagrams and to print the PDF
- Optional: Python 3 with [pypdf](https://pypi.org/project/pypdf/), to write the title, author and keywords into the PDF metadata

The print stylesheet uses the Charter and Inter typefaces when they are installed, and falls back to Georgia and Helvetica or Arial when they are not.

## Build

```sh
./tools/proposal-pdf/build.sh
```

Environment variables can override the defaults:

| Variable | Purpose | Default |
|---|---|---|
| `CHROME` | Path to the Chrome or Chromium executable | The standard macOS location of Google Chrome |
| `MMDC` | Command that runs Mermaid CLI | `npx --yes @mermaid-js/mermaid-cli@12.2.0` |
| `PYTHON` | Python interpreter with pypdf installed | `python3` |
| `OUT` | Output path | `docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf` |

## Files

| File | Role |
|---|---|
| `build.sh` | Runs pandoc, renders the diagrams, prints the PDF with headless Chrome and sets the metadata |
| `pdf-filter.lua` | Pandoc filter that renders each Mermaid block to inline SVG, attaches figure captions and marks the reference list |
| `mermaid-config.json` | Print theme and layout settings for the diagrams |
| `proposal.css` | A4 print stylesheet: typography, tables, figures, page numbers and footer |
| `template.html` | Minimal HTML template used by pandoc |

After editing `docs/research-proposal.md`, rebuild the PDF and commit both files together, so that the two editions stay identical.
