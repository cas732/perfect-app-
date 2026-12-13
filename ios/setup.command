#!/bin/bash
# Erzeugt das Xcode-Projekt und öffnet es. Einfach doppelklicken (beim ersten Mal: Rechtsklick → Öffnen).
set -e
cd "$(dirname "$0")"

if command -v xcodegen >/dev/null 2>&1; then
  XG=xcodegen
else
  if [ ! -x .tools/xcodegen/bin/xcodegen ]; then
    echo "Lade XcodeGen herunter …"
    mkdir -p .tools
    curl -fsSL -o .tools/xcodegen.zip https://github.com/yonaskolb/XcodeGen/releases/latest/download/xcodegen.zip
    unzip -oq .tools/xcodegen.zip -d .tools
  fi
  XG=.tools/xcodegen/bin/xcodegen
fi

"$XG" generate
open PerfectApp.xcodeproj
echo "Fertig. Xcode ist offen."
