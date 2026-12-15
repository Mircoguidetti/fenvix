#!/bin/bash
# Compila rocket/FnxRocket.scala contro il jar di rocket-chip (S8b) con lo scalac 2.13.12 e il plugin di Chisel 6.7.0
# scaricati da mill (cache di coursier). Uscita: classi in $STRUMENTI/src-rocket/fnx-classi.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}
J=$S/jdk17/jdk-17.0.13+11/bin/java
M=/root/.cache/coursier/v1/https/repo1.maven.org/maven2
SC=$M/org/scala-lang
CP_SCALA=$SC/scala-compiler/2.13.12/scala-compiler-2.13.12.jar:$SC/scala-library/2.13.12/scala-library-2.13.12.jar:$SC/scala-reflect/2.13.12/scala-reflect-2.13.12.jar
PLUGIN=$M/org/chipsalliance/chisel-plugin_2.13.12/6.7.0/chisel-plugin_2.13.12-6.7.0.jar
A=$S/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar
OUT=$S/src-rocket/fnx-classi
mkdir -p "$OUT"
"$J" -cp "$CP_SCALA" scala.tools.nsc.Main -usejavacp -classpath "$A" -Xplugin:"$PLUGIN" -Ymacro-annotations \
  -d "$OUT" "$QUI/FnxRocket.scala"
echo "classi in $OUT"
