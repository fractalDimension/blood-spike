#!/bin/sh
# Builds the simulation to WebAssembly and puts it inside the page: build/food-seeker.html
set -eu
cd "$(dirname "$0")"
mkdir -p build
blood build spike.main --target wasm32-unknown-unknown --emit cdylib -o build/spike.wasm
python3 - <<'PY'
import base64, pathlib
wasm = base64.b64encode(pathlib.Path("build/spike.wasm").read_bytes()).decode()
page = pathlib.Path("viewer/index.html").read_text()
assert page.count("__SPIKE_WASM__") == 1
pathlib.Path("build/food-seeker.html").write_text(page.replace("__SPIKE_WASM__", wasm))
PY
echo "open build/food-seeker.html"
