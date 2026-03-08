#!/usr/bin/env bash
# Ollama Model Manager – local dev server
# Run: bash serve.sh
PORT=${1:-8080}
echo "Ollama Model Manager → http://localhost:$PORT"
echo "Press Ctrl+C to stop."
python3 -m http.server "$PORT" --bind 0.0.0.0
