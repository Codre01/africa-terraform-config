#!/usr/bin/env bash
# test-coverage.sh — report which modules have tests, examples, and docs.
#
# Usage: ./scripts/test-coverage.sh [--markdown]
# Exit code is always 0; this is a reporting tool, not a gate.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MARKDOWN=0
[[ "${1:-}" == "--markdown" ]] && MARKDOWN=1

# A module "has a test" when a fixture under tests/fixtures sources it.
has_test() {
  grep -rq "modules/$1/$2" "$REPO_ROOT/tests/fixtures" 2>/dev/null
}

has_example() {
  grep -rq "modules/$1/$2" "$REPO_ROOT/examples" 2>/dev/null
}

has_docs() {
  [[ -f "$REPO_ROOT/modules/$1/$2/README.md" ]]
}

marker() {
  if [[ "$1" == "0" ]]; then
    [[ "$MARKDOWN" == "1" ]] && echo "yes" || echo "yes"
  else
    [[ "$MARKDOWN" == "1" ]] && echo "—" || echo "no"
  fi
}

printf "%-24s %-8s %-8s %-8s\n" "MODULE" "TESTS" "EXAMPLE" "DOCS"
for cloud in aws azure; do
  for dir in "$REPO_ROOT/modules/$cloud"/*/; do
    name="$(basename "$dir")"
    t=1; e=1; d=1
    has_test "$cloud" "$name" && t=0
    has_example "$cloud" "$name" && e=0
    has_docs "$cloud" "$name" && d=0
    printf "%-24s %-8s %-8s %-8s\n" "$cloud/$name" "$(marker $t)" "$(marker $e)" "$(marker $d)"
  done
done

echo
echo "Example stacks:"
for dir in "$REPO_ROOT"/examples/*/*/; do
  [[ -d "$dir" ]] || continue
  rel="${dir#$REPO_ROOT/}"
  rel="${rel%/}"
  if grep -rq "$rel" "$REPO_ROOT/tests" 2>/dev/null; then
    printf "  %-40s covered by terratest\n" "$rel"
  else
    printf "  %-40s not covered by terratest\n" "$rel"
  fi
done
