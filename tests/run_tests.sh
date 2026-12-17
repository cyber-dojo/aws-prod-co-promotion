#!/usr/bin/env bash
set -Eeu

readonly my_dir="$(cd "$(dirname "${0}")" && pwd)"

# Every test file runs, even after one fails, so each run reports all failures.
failed=()
echo
for test_file in ${my_dir}/test_*; do
  if ! ${test_file}; then
    failed+=("${test_file##*/}")
  fi
done

if [ ${#failed[@]} -ne 0 ]; then
  >&2 echo "FAILED test files: ${failed[*]}"
  exit 1
fi
