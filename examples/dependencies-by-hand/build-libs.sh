#!/usr/bin/env bash
# Build the three library JARs into out/lib.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH
rm -rf out
mkdir -p out/lib

javac -d out/classes/text-1.0 text-1.0/text/Text.java
jar --create --file out/lib/text-1.0.jar \
    -C out/classes/text-1.0 . -C text-1.0 META-INF

javac -d out/classes/text-2.0 text-2.0/text/Text.java
jar --create --file out/lib/text-2.0.jar \
    -C out/classes/text-2.0 . -C text-2.0 META-INF

# The greeting library needs text 2.0.
javac -cp out/lib/text-2.0.jar -d out/classes/greeting-1.0 \
    greeting-1.0/greeting/Greeting.java
jar --create --file out/lib/greeting-1.0.jar \
    -C out/classes/greeting-1.0 . -C greeting-1.0 META-INF
