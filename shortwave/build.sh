#!/bin/sh
# Builds the simulation to WebAssembly and puts it inside the page: build/shortwave-explorer.html
set -eu
cd "$(dirname "$0")"
mkdir -p build
blood build explorer.main --target wasm32-unknown-unknown --emit cdylib -o build/explorer.wasm
python3 - <<'PY'
import base64, pathlib
wasm = base64.b64encode(pathlib.Path("build/explorer.wasm").read_bytes()).decode()
page = pathlib.Path("viewer/index.html").read_text()
assert page.count("__EXPLORER_WASM__") == 1
pathlib.Path("build/shortwave-explorer.html").write_text(page.replace("__EXPLORER_WASM__", wasm))
PY
echo "open build/shortwave-explorer.html"
