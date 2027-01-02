#!/bin/sh
# Takes the shapes from the engine and compiles the light program for this machine
set -e
cd "$(dirname "$0")"
cp ../src/math.blood ../src/shapes.blood ../src/scene.blood .
blood check
BLOOD_CPU=native blood build perpetuo.main --emit exe -o bake
