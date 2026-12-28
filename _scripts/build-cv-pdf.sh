#!/bin/sh
# Regenerates the PDFs in resume/ from the general and AI resume pages, in
# English and Italian, using their print stylesheet.
# Needs a Chromium-based browser; set BROWSER to override the default (Brave).
set -eu
cd "$(dirname "$0")/.."
BROWSER="${BROWSER:-/Applications/Brave Browser.app/Contents/MacOS/Brave Browser}"
for pair in "index.html cv.pdf" "it/index.html cv-it.pdf" "ai/index.html cv-ai.pdf" "ai/it/index.html cv-ai-it.pdf"; do
  set -- $pair
  rm -f "resume/$2"
  # The browser can exit non-zero from its shutdown watchdog after writing the
  # PDF, so success is judged by the file, not the exit code.
  "$BROWSER" --headless --disable-gpu --no-pdf-header-footer \
    --print-to-pdf="$PWD/resume/$2" "file://$PWD/resume/$1" || true
  # It also keeps running briefly; a second launch would hand off to it and
  # exit without printing.
  while pgrep -f -- "--print-to-pdf=$PWD/resume/$2" >/dev/null; do sleep 1; done
  test -s "resume/$2" || { echo "resume/$2 was not written" >&2; exit 1; }
  echo "$2: $(pdfinfo "resume/$2" | grep Pages)"
done
