#!/bin/bash
set -euo pipefail

# Work in $SRC if set, otherwise in the parent directory of bin/
cd "${SRC:-$(dirname "$0")/..}"

# Defaults when the script is not started from the VS Code tasks
export GEM_HOME="${GEM_HOME:-$PWD/.gems}"
export BUNDLE_PATH="${BUNDLE_PATH:-$PWD/.gems}"
export PATH="$GEM_HOME/bin:$PATH"

# Remove any previous installation (full clean reinstall)
rm -rf Gemfile.lock
rm -rf .bundle
rm -rf .bundle-home
rm -rf .gems
rm -rf vendor

# Check that the Xcode Command Line Tools are installed
xcode-select -p > /dev/null 2>&1 || { echo "Run: xcode-select --install"; exit 1; }

# The default SDK no longer ships the headers of the system Ruby (2.6).
# Pick the SDK that contains them for this Ruby's architecture.
ARCH="$(/usr/bin/ruby -rrbconfig -e 'print RbConfig::CONFIG["arch"]')"
HDR="System/Library/Frameworks/Ruby.framework/Versions/2.6/usr/include/ruby-2.6.0/$ARCH/ruby/config.h"
unset SDKROOT_FOUND
for sdk in /Library/Developer/CommandLineTools/SDKs/MacOSX*.sdk; do
  if [ -f "$sdk/$HDR" ]; then export SDKROOT="$sdk"; SDKROOT_FOUND=1; break; fi
done
[ -n "${SDKROOT_FOUND:-}" ] || { echo "Ruby headers not found for $ARCH"; exit 1; }
echo "Using SDK: $SDKROOT"

# C++ standard library headers (needed by eventmachine).
# They may live in a different SDK than the one selected above.
for base in "$SDKROOT" /Library/Developer/CommandLineTools /Library/Developer/CommandLineTools/SDKs/MacOSX*.sdk; do
  if [ -f "$base/usr/include/c++/v1/iostream" ]; then
    export CPLUS_INCLUDE_PATH="$base/usr/include/c++/v1"
    echo "Using libc++ headers: $CPLUS_INCLUDE_PATH"
    break
  fi
done

# Bundler compatible with Ruby 2.6, installed in GEM_HOME (.gems)
/usr/bin/gem install bundler -v 2.4.22 --no-document

# Gems installed in BUNDLE_PATH (.gems)
/usr/bin/bundle _2.4.22_ install
