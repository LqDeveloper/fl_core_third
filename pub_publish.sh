#!/bin/bash
#
# Publish fl_core_third to pub.dev
#
# Usage:
#   ./pub_publish.sh          # dry-run (default)
#   ./pub_publish.sh --live   # actually publish
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== fl_core_third publish script ==="
echo "Package: fl_core_third"
echo "Version: $(grep 'version:' pubspec.yaml | head -1 | awk '{print $2}')"
echo ""

# Step 1: Run static analysis
echo ">>> Step 1: dart analyze..."
dart analyze lib/
echo "✅ analyze passed"
echo ""

# Step 2: Check git status
echo ">>> Step 2: git status..."
if [[ -n "$(git status --porcelain)" ]]; then
  echo "⚠️  Uncommitted changes detected:"
  git status --short
  echo ""
  read -r -p "Continue with uncommitted changes? [y/N] " reply
  if [[ ! "$reply" =~ ^[Yy]$ ]]; then
    echo "Aborted. Commit your changes first:"
    echo "  git add -A && git commit -m \"chore: prepare v<version>\""
    exit 1
  fi
else
  echo "✅ working tree is clean"
fi
echo ""

# Step 3: Dry run or publish
MODE="${1:---dry-run}"
if [[ "$MODE" == "--live" ]]; then
  echo ">>> Step 3: Publishing to pub.dev..."
  echo "⚠️  This will publish the package to https://pub.dev"
  read -r -p "Are you sure? [y/N] " reply
  if [[ "$reply" =~ ^[Yy]$ ]]; then
    dart pub publish
    echo "✅ published!"
  else
    echo "Aborted."
    exit 1
  fi
else
  echo ">>> Step 3: Dry run (pub publish --dry-run)..."
  dart pub publish --dry-run
  echo ""
  echo "✅ dry-run passed"
  echo ""
  echo "To publish for real:"
  echo "  ./pub_publish.sh --live"
fi
