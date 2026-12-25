#!/usr/bin/env bash
# The local check: run every snippet and example, then build the site.
set -uo pipefail
cd "$(dirname "$0")/.."

java_version=$(java -XshowSettings:properties -version 2>&1 | awk '$1 == "java.specification.version" { print $3 }')
if [[ -z "$java_version" || "$java_version" -lt 25 ]]; then
  echo "Java 25 or newer is required. Found: ${java_version:-none}" >&2
  exit 1
fi

passed=0
failed=0
report() {
  if [[ $1 -eq 0 ]]; then
    passed=$((passed + 1))
    echo "ok    $2"
  else
    failed=$((failed + 1))
    echo "FAIL  $2"
  fi
}

shopt -s nullglob

# Single files: the program must exit 0 and print what its .expected file says.
for source in snippets/*/*.java; do
  expected="${source%.java}.expected"
  output=$(java "$source")
  status=$?
  if [[ $status -eq 0 && -f "$expected" ]]; then
    diff <(printf '%s\n' "$output") "$expected"
    status=$?
  fi
  report $status "$source"
done

# Projects: each one has its own check.sh.
for check in examples/*/check.sh; do
  bash "$check"
  report $? "${check%/check.sh}"
done

echo "$passed passed, $failed failed"
[[ $failed -eq 0 ]] || exit 1

cd web || exit 1
export ASTRO_TELEMETRY_DISABLED=1
[[ -d node_modules ]] || npm install || exit 1
npm run build
