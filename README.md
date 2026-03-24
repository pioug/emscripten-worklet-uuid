# Emscripten AudioWorklet UUID repro

Minimal standalone repro for `uuid_generate()` inside an Emscripten `-sENVIRONMENT=worklet` bundle.

The processor calls `uuid_generate()` five times from `AudioWorkletGlobalScope` and posts the resulting UUID strings back to the main thread.

There is no shim in this repro.

`build.sh` prefers the bootstrapped upstream `emscripten` checkout in `.deps/emscripten-head`. This workspace is currently on `HEAD` commit `26c8e9df34b9c73709908f6478e76f82b2aac3a8`, which includes the AudioWorklet `crypto` fix.

With that `HEAD`, Emscripten's AudioWorklet `randomFill` path returns `ENOTSUP`. `uuid_generate()` then falls back to deterministic output, so every call returns the same UUID. In Chrome, this repro currently yields `00000000-0000-4000-8000-000000000000` on every call.

## Build

To reproduce against the same upstream `HEAD` used here:

```bash
git clone --depth 1 https://github.com/emscripten-core/emscripten.git .deps/emscripten-head
(cd .deps/emscripten-head && npm_config_cache=$PWD/.npm-cache ./bootstrap)
```

Then build the repro:

```bash
./build.sh
```

## Run

```bash
python3 -m http.server 8000
```

Open `http://127.0.0.1:8000/test.html` and click `Run repro`.

The page reports `allSame: true` and `uniqueCount: 1` when the bug reproduces.
