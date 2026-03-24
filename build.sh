#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

HEAD_EMSCRIPTEN_DIR="${EMSCRIPTEN_HEAD_DIR:-$PWD/.deps/emscripten-head}"
if [[ -f "$HEAD_EMSCRIPTEN_DIR/emcc.py" ]]; then
  EMCC=(python3 "$HEAD_EMSCRIPTEN_DIR/emcc.py")
  export EM_CONFIG="${EM_CONFIG:-$PWD/emscripten_config}"
  export EM_CACHE="${EM_CACHE:-$PWD/.emcache-head}"
  export EM_LLVM_ROOT="${EM_LLVM_ROOT:-$(em-config LLVM_ROOT)}"
  export EM_BINARYEN_ROOT="${EM_BINARYEN_ROOT:-$(em-config BINARYEN_ROOT)}"
  export EM_NODE_JS="${EM_NODE_JS:-$(em-config NODE_JS | python3 -c "import ast, sys; value = ast.literal_eval(sys.stdin.read().strip()); print(value[0] if isinstance(value, list) else value)")}"
else
  EMCC=(emcc)
  export EM_CACHE="${EM_CACHE:-$PWD/.emcache}"
fi

"${EMCC[@]}" main.c \
  -O0 \
  -sASSERTIONS=1 \
  -sENVIRONMENT=worklet \
  -sSINGLE_FILE=1 \
  -sWASM_ASYNC_COMPILATION=0 \
  -sEXPORTED_FUNCTIONS="['_generate_uuid']" \
  --extern-post-js processor.js \
  -o repro.js
