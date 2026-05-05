#!/bin/bash

# Ollama initialization script - starts server and pulls model if needed

echo "🚀 Starting Ollama server..."
ollama serve > /tmp/ollama.log 2>&1 &
OLLAMA_PID=$!

# Wait for Ollama API to be ready
echo "⏳ Waiting for Ollama API on port 11434..."
MAX_RETRIES=120
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
  if timeout 1 bash -c "echo > /dev/tcp/localhost/11434" 2>/dev/null; then
    echo "✅ Ollama API is responding"
    break
  fi
  RETRY_COUNT=$((RETRY_COUNT + 1))
  if [ $((RETRY_COUNT % 20)) -eq 0 ]; then
    echo "   Waiting... ($RETRY_COUNT/$MAX_RETRIES seconds)"
  fi
  sleep 1
done

if [ $RETRY_COUNT -ge $MAX_RETRIES ]; then
  echo "⚠️  Ollama API timeout (still starting), continuing anyway..."
fi

sleep 2

# Check if model is cached
echo "📥 Checking for $OLLAMA_MODEL model..."
if ollama list | grep -q "$OLLAMA_MODEL"; then
  echo "✅ $OLLAMA_MODEL model already cached"
else
  echo "📥 Pulling $OLLAMA_MODEL (first run, ~5-10 minutes)..."
  ollama pull $OLLAMA_MODEL
  if [ $? -eq 0 ]; then
    echo "✅ Model pulled successfully"
  else
    echo "⚠️  Model pull failed, but server is running"
  fi
fi

echo "🎯 Ollama initialization complete!"
echo "📡 API ready at: http://localhost:11434"
echo "📊 Model: $OLLAMA_MODEL"
echo ""

# Keep Ollama server as the main process
kill $OLLAMA_PID 2>/dev/null
exec ollama serve
