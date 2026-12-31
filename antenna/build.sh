#!/bin/sh
# Builds the simulation to WebAssembly and puts it inside the page: build/plane-tracker.html
set -eu
cd "$(dirname "$0")"
mkdir -p build
blood build tracker.main --target wasm32-unknown-unknown --emit cdylib -o build/tracker.wasm
python3 - <<'PY'
import base64, pathlib
wasm = base64.b64encode(pathlib.Path("build/tracker.wasm").read_bytes()).decode()
page = pathlib.Path("viewer/index.html").read_text()
assert page.count("__TRACKER_WASM__") == 1
pathlib.Path("build/plane-tracker.html").write_text(page.replace("__TRACKER_WASM__", wasm))
PY
echo "open build/plane-tracker.html"
