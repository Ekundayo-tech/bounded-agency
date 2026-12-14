#!/usr/bin/env bash
# Builds the PDF edition of the research proposal:
#   docs/research-proposal.md  ->  docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf
#
# Requirements: pandoc 3.x, Node.js 18 or later (for Mermaid CLI) and Google Chrome or Chromium.
# Optional: Python 3 with pypdf, to write title, author and keywords into the PDF metadata.
#
# Environment overrides:
#   CHROME   path to the Chrome or Chromium executable
#   MMDC     command that runs Mermaid CLI (default: npx --yes @mermaid-js/mermaid-cli@12.2.0)
#   PYTHON   Python interpreter that has pypdf installed (default: python3)
#   OUT      output path for the PDF
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SRC="$ROOT/docs/research-proposal.md"
OUT="${OUT:-$ROOT/docs/Bounded_Agency_AI_Safety_Research_Proposal.pdf}"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
PYTHON="${PYTHON:-python3}"
export MMDC="${MMDC:-npx --yes @mermaid-js/mermaid-cli@12.2.0}"
export PUPPETEER_SKIP_DOWNLOAD=1

command -v pandoc >/dev/null || { echo "pandoc is required" >&2; exit 1; }
[ -x "$CHROME" ] || { echo "Chrome not found at: $CHROME (set CHROME)" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# Mermaid CLI drives the same Chrome through Puppeteer.
printf '{ "executablePath": "%s", "args": ["--no-sandbox"] }\n' "$CHROME" > "$WORK/puppeteer.json"
export MERMAID_CONFIG="$HERE/mermaid-config.json"
export PUPPETEER_CONFIG="$WORK/puppeteer.json"
export DIAGRAM_DIR="$WORK"

pandoc "$SRC" \
  --from gfm --to html5 --standalone \
  --template "$HERE/template.html" \
  --lua-filter "$HERE/pdf-filter.lua" \
  --css "$HERE/proposal.css" --embed-resources \
  --metadata pagetitle="Bounded Agency: Independent Policy Enforcement for Tool-Using AI Agents (Research Proposal)" \
  --metadata author-meta="Emmanuel Ekundayo" \
  --metadata description-meta="Six-month AI safety research proposal on independently enforced permissions for tool-using AI agents. Planned research; no results yet." \
  --output "$WORK/proposal.html"

"$CHROME" --headless --disable-gpu --no-pdf-header-footer --virtual-time-budget=10000 \
  --print-to-pdf="$WORK/proposal.pdf" "file://$WORK/proposal.html" 2>/dev/null

if "$PYTHON" -c "import pypdf" 2>/dev/null; then
  "$PYTHON" - "$WORK/proposal.pdf" "$OUT" <<'PY'
import sys
from pypdf import PdfReader, PdfWriter
reader = PdfReader(sys.argv[1])
writer = PdfWriter(clone_from=reader)
writer.add_metadata({
    "/Title": "Bounded Agency: Independent Policy Enforcement for Tool-Using AI Agents. Research Proposal, Version 1.0",
    "/Author": "Emmanuel Ekundayo",
    "/Subject": "AI safety research proposal (planned research; no experiments run, no results)",
    "/Keywords": "AI safety; AI agents; agent security; agent control; policy enforcement; prompt injection; human oversight; adversarial evaluation",
})
with open(sys.argv[2], "wb") as f:
    writer.write(f)
PY
else
  cp "$WORK/proposal.pdf" "$OUT"
  echo "Note: pypdf not available; PDF metadata (author, keywords) not set." >&2
fi

echo "Wrote $OUT"
