#!/usr/bin/env bash
# Build the browser (WebGL2 / WASM) version of BTA into web/dist/.
# Requires Emscripten: https://emscripten.org/docs/getting_started/downloads.html
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v em++ >/dev/null 2>&1; then
  if [ -f "$HOME/emsdk/emsdk_env.sh" ]; then
    # shellcheck disable=SC1091
    source "$HOME/emsdk/emsdk_env.sh" >/dev/null 2>&1
  fi
fi
command -v em++ >/dev/null 2>&1 || { echo "error: em++ not found — install Emscripten first" >&2; exit 1; }

mkdir -p web/dist
# BTA_OPT=-O1 ./web/build.sh gives a faster-linking development build.
em++ ${BTA_OPT:--O2} -std=c++17 BTA.cpp -o web/dist/index.html \
  --shell-file web/shell.html \
  -sFULL_ES3=1 -sMAX_WEBGL_VERSION=2 -sMIN_WEBGL_VERSION=2 \
  -sASYNCIFY=1 \
  -sEXIT_RUNTIME=0 \
  -sINITIAL_MEMORY=268435456 -sALLOW_MEMORY_GROWTH=1 \
  -sSTACK_SIZE=8388608 \
  -sEXPORTED_FUNCTIONS=_main,_bta_audio_fill,_malloc,_free \
  -sEXPORTED_RUNTIME_METHODS=HEAP16

cp web/manifest.webmanifest web/sw.js web/icon-192.png web/icon-512.png web/dist/
echo "Web build ready in web/dist/ (serve it over http://localhost or https)"
