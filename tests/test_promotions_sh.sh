#!/usr/bin/env bash

readonly my_dir="$(cd "$(dirname "${0}")" && pwd)"
readonly kosli_error="Error: Access denied to /api/v2/env-diff/cyber-dojo"

test_SUCCESS_help_written_to_stdout() { :; }

test___SUCCESS_dash_h_prints_help()
{
  ${my_dir}/../bin/promotions.sh -h >${stdoutF} 2>${stderrF}
  echo $? >${statusF}
  assert_status_equals 0
  assert_stdout_equals "$(cat "${my_dir}/expected/promotions_sh_help.txt")"
  assert_stderr_equals ""
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

test_FAILURE_with_diagnostic_on_stderr() { :; }

test___FAILURE_kosli_error_is_the_only_diagnostic()
{
  run_promotions_sh_with_failing_kosli
  assert_status_not_equals 0
  assert_stdout_equals ""
  assert_stderr_equals "${kosli_error}"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

run_promotions_sh_with_failing_kosli()
{
  local -r fake_bin="${SHUNIT_TMPDIR}/fake-kosli-bin"
  mkdir -p "${fake_bin}"
  printf '%s\n' \
    '#!/usr/bin/env bash' \
    ">&2 echo '${kosli_error}'" \
    'exit 1' \
    > "${fake_bin}/kosli"
  chmod +x "${fake_bin}/kosli"
  PATH="${fake_bin}:${PATH}" ${my_dir}/../bin/promotions.sh >${stdoutF} 2>${stderrF}
  status=$?
  echo ${status} >${statusF}
}

echo "::${0##*/}"
. ${my_dir}/shunit2_helpers.sh
. ${my_dir}/shunit2
