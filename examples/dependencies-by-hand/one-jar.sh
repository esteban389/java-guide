#!/usr/bin/env bash
# Put the application and its two libraries into one JAR, out/one.jar.
# Run build-libs.sh first.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH
rm -rf out/app out/one out/one.jar

javac -cp out/lib/greeting-1.0.jar -d out/app app/demo/Main.java

# The second jar --extract command replaces each file that the first one
# also extracted.
jar --extract --file out/lib/greeting-1.0.jar --dir out/one
jar --extract --file out/lib/text-2.0.jar --dir out/one
cp -R out/app/. out/one/

jar --create --file out/one.jar --main-class demo.Main -C out/one .
