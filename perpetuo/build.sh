#!/bin/sh
# Checks the sources and compiles them into perpetuo.wasm
set -e
cd "$(dirname "$0")/src"
blood check
blood build perpetuo.raiz --emit cdylib --target wasm32-unknown-unknown -o ../perpetuo.wasm
