#!/usr/bin/env bash
# Build out/app.jar with javac and jar.
set -euo pipefail
cd "$(dirname "$0")"

# javac does not delete the class file of a source file that you deleted.
rm -rf out
mkdir -p out/classes

find src -name '*.java' | sort > out/sources.txt
javac --release 25 -d out/classes @out/sources.txt

cp -R resources/. out/classes

jar --create --file out/app.jar --main-class guide.app.Main \
    --manifest manifest.txt -C out/classes .
