#!/bin/sh
# Checks the sources and compiles them into velador.wasm
set -e
cd "$(dirname "$0")/src"
blood check
blood build velador.raiz --emit cdylib --target wasm32-unknown-unknown -o ../velador.wasm
