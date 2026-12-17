#!/usr/bin/env bash
set -Eeu

readonly my_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "${1:-}" == "-h" ]; then
  cat <<'EOF'
Use: bin/promotions.sh [-h]

Prints, as JSON, one entry per Artifact to promote from aws-beta to aws-prod.
Gets the snapshot diff from Kosli with bin/create_snapshot_diff_json.sh
and runs bin/promotions.py on it only if that Kosli call succeeds.
Needs KOSLI_API_TOKEN, as the cyber-dojo Kosli org is private.

Also writes all-annotations.txt (git-ignored) to the current directory.
It holds one --annotate "<service>_diff_URL=<url>" flag per promotion,
each <url> being that promotion's deployment_diff_url. The workflows pass
these flags to kosli attest generic with $(cat all-annotations.txt).

Options:
  -h    Show this help

Example:
  KOSLI_API_TOKEN=<token> bin/promotions.sh
EOF
  exit 0
fi

# Capturing the diff before running promotions.py means a failing
# kosli call exits here, leaving its own error as the only diagnostic.
diff="$("${my_dir}/create_snapshot_diff_json.sh")"
python3 "${my_dir}/promotions.py" <<< "${diff}"
