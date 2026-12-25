#!/usr/bin/env bash
# Compile with javac, make a JAR with jar, run it, and check the output.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf out
javac -d out/classes src/guide/Main.java
jar --create --file out/app.jar --main-class guide.Main -C out/classes .
diff <(java -jar out/app.jar) expected.txt
