#!/bin/bash
set -euo pipefail

# Work in $SRC if set, otherwise in the parent directory of bin/
cd "${SRC:-$(dirname "$0")/..}"

# Defaults when the script is not started from the VS Code tasks
export GEM_HOME="${GEM_HOME:-$PWD/.gems}"
export BUNDLE_PATH="${BUNDLE_PATH:-$PWD/.gems}"
export PATH="$GEM_HOME/bin:$PATH"

# Default command: serve with livereload, listening on localhost only
if [ $# -eq 0 ]; then
  set -- serve --livereload --host 127.0.0.1
fi

# Run Jekyll inside the macOS sandbox (Seatbelt profile)
exec /usr/bin/sandbox-exec \
  -D PROJECT="$(pwd -P)" \
  -D HOME="$HOME" \
  -f .jekyll.sb \
  /usr/bin/bundle _2.4.22_ exec jekyll "$@"
