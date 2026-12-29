#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
for src in tests/{mixer,labtest,owners,route,roundtrip,cancel}.cpp examples/offline.cpp; do
  bin="build/$(basename "$src" .cpp)"
  "${CXX:-c++}" -std=c++17 -pthread -Wall -Wextra -Werror -O2 -Iinclude "$src" -o "$bin"
  "$bin"
  echo "PASS $src"
done
