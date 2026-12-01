#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
uv sync --locked --extra dev
uv run --locked --extra dev python - <<'PY'
import importlib.util

unexpected: list[str] = [
    name
    for name in ("mlx", "mlx_metal", "mlx_whisper")
    if importlib.util.find_spec(name) is not None
]
if unexpected:
    raise SystemExit(f"CPU-only environment unexpectedly contains: {unexpected}")
print("CPU-only dependency set confirmed")
PY

make test-all build-server
uv run --locked --extra dev python tests/python/smoke_whisper_server_binary.py --healthcheck dist/whisper_server
