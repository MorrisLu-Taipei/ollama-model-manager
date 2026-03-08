#!/usr/bin/env bash
# Fix Ollama CORS so index.html works directly from file:// (no web server needed)
# Run with: sudo bash fix-ollama-cors.sh

set -e

echo "==> Killing existing Ollama processes..."
kill $(pgrep -f "ollama serve") 2>/dev/null || true
pkill -9 -f "ollama serve" 2>/dev/null || true
sleep 2

echo "==> Writing permanent environment config to /etc/default/ollama..."
cat > /etc/default/ollama <<'EOF'
OLLAMA_ORIGINS=*
EOF

echo "==> Starting Ollama with OLLAMA_ORIGINS=*..."
export OLLAMA_ORIGINS='*'
nohup /bin/ollama serve >> /tmp/ollama.log 2>&1 &
OLLAMA_PID=$!
echo "    Ollama PID: $OLLAMA_PID"

echo "==> Waiting for Ollama to be ready..."
for i in $(seq 1 10); do
  sleep 1
  STATUS=$(curl -s --max-time 2 -o /dev/null -w "%{http_code}" -H "Origin: null" http://127.0.0.1:11434/api/tags 2>/dev/null)
  if [ "$STATUS" = "200" ]; then
    echo "✅ CORS fixed! Ollama accepts null-origin requests (file:// pages)."
    echo "   You can now open index.html directly in Firefox or Chrome."
    exit 0
  fi
  echo "   [$i/10] Waiting... (HTTP $STATUS)"
done

echo "⚠️  Ollama started but CORS may still not be set. Check /tmp/ollama.log"
cat /tmp/ollama.log | tail -20
