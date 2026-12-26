#!/usr/bin/env bash
# Build the project of the page with Maven, and run the JAR.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH

if ! command -v mvn >/dev/null; then
  echo "check failed: mvn is not installed" >&2
  exit 1
fi

# This script looks for English messages. Set the language for Maven and java.
export MAVEN_OPTS="${MAVEN_OPTS:-} -Duser.language=en"
java() { command java -Duser.language=en "$@"; }

rm -rf target
mvn -B -q package
diff <(java -cp target/greet-1.0.jar guide.app.Main Ada) expected.txt
