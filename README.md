# Ollama Setup

A Docker Compose configuration for running [Ollama](https://ollama.ai) locally with automatic model management.

## Overview

This project provides a containerized Ollama service that automatically pulls and caches the `llama3.2` language model on first run. It's designed for local AI model inference with persistent storage of downloaded models.

## Prerequisites

- [Docker](https://www.docker.com/products/docker-desktop) installed and running
- [Docker Compose](https://docs.docker.com/compose/) v1.29+
- At least 8GB of free disk space (model size varies by model)
- ~8GB+ of RAM for optimal performance

## Configuration

The project uses a `.env` file for configuration. Key variables:

- `OLLAMA_MODEL`: The model to pull and use (default: `llama3.2`)
- `OLLAMA_HOST`: The host and port for the API (default: `0.0.0.0:11434`)

Add the `.env` file to customize these values before starting the service.

## Quick Start

### Start Ollama

```bash
docker-compose -f docker-compose.ollama.yml up -d
```

The service will:
1. Start the Ollama server
2. Wait for the API to be ready (port 11434)
3. Pull the model specified in `.env` on first run (~5-10 minutes depending on model size, subsequent runs are instant)
4. Keep the server running in the background

### Verify It's Running

```bash
# Check if the container is healthy
docker-compose -f docker-compose.ollama.yml ps

# Test the API
curl http://localhost:11434/api/tags
```

## Usage

### Using the Ollama CLI

```bash
# Access the container
docker-compose -f docker-compose.ollama.yml exec ollama ollama list

# Run the configured model
docker-compose -f docker-compose.ollama.yml exec ollama ollama run $(grep OLLAMA_MODEL .env | cut -d '=' -f2)
```

### Using the API

The Ollama API is available at `http://localhost:11434`

**Generate text:**
```bash
curl http://localhost:11434/api/generate -d '{
  "model": "MODEL_NAME",
  "prompt": "Why is the sky blue?",
  "stream": false
}'
```

**Chat completion:**
```bash
curl http://localhost:11434/api/chat -d '{
  "model": "MODEL_NAME",
  "messages": [
    {"role": "user", "content": "Hello!"}
  ],
  "stream": false
}'
```

Replace `MODEL_NAME` with the value from your `.env` file (e.g., `llama3.2`).

### Python Integration

```python
import requests
import os
from dotenv import load_dotenv

load_dotenv()
model = os.getenv("OLLAMA_MODEL", "llama3.2")

response = requests.post(
    "http://localhost:11434/api/generate",
    json={
        "model": model,
        "prompt": "What is machine learning?",
        "stream": False
    }
)

print(response.json()["response"])
```

## Project Structure

```
ollama-setup/
├── docker-compose.ollama.yml    # Docker Compose configuration
├── ollama-init.sh               # Initialization script (runs in container)
├── .env                         # Environment variables configuration
└── README.md                    # This file
```

### Files

- **docker-compose.ollama.yml**: Defines the Ollama service, port mapping, volumes, and health checks
- **ollama-init.sh**: Startup script that runs inside the container to start the server and pull the model
- **.env**: Configuration file for environment variables (model name, host, etc.)

## Common Commands

| Command | Description |
|---------|-------------|
| `docker-compose -f docker-compose.ollama.yml up -d` | Start Ollama in the background |
| `docker-compose -f docker-compose.ollama.yml down` | Stop Ollama |
| `docker-compose -f docker-compose.ollama.yml logs -f` | View logs |
| `docker-compose -f docker-compose.ollama.yml ps` | Check status |
| `docker-compose -f docker-compose.ollama.yml restart` | Restart the service |

## Troubleshooting

### Container won't start
```bash
# Check the logs
docker-compose -f docker-compose.ollama.yml logs ollama

# Ensure Docker daemon is running
docker ps
```

### Model pull fails
- This is often due to network issues. The server will still run; you can manually pull the model later:
  ```bash
  docker-compose -f docker-compose.ollama.yml exec ollama ollama pull $(grep OLLAMA_MODEL .env | cut -d '=' -f2)
  ```

### Port 11434 already in use
Edit `docker-compose.ollama.yml` and change the port mapping:
```yaml
ports:
  - "11435:11434"  # Maps port 11435 on host to 11434 in container
```

### Models not persisting
The `ollama_data` volume persists model data. To preserve models:
- Don't run `docker-compose down -v` (the `-v` flag removes volumes)
- Use `docker-compose down` alone to stop while keeping data

### Out of memory errors
Increase the RAM available to Docker or reduce model usage. You can also switch to a smaller model by modifying the initialization script.

## Performance Tips

- First run takes longer as the model is downloaded (~5-10 minutes)
- Subsequent runs are much faster as the model is cached
- The health check (10s intervals) verifies the API is responsive
- Models are stored in a Docker volume for persistence across restarts

## Customization

### Change the Model

Edit the `.env` file and update `OLLAMA_MODEL` to your preferred model:
```
OLLAMA_MODEL=your-model-name
```

Available models can be found at https://ollama.ai/library

**Note:** Stop the service before changing the model:
```bash
docker-compose -f docker-compose.ollama.yml down
```

Then restart it with the new model configuration:
```bash
docker-compose -f docker-compose.ollama.yml up -d
```

### Adjust Resources

In `docker-compose.ollama.yml`, add resource limits:
```yaml
services:
  ollama:
    # ... existing config ...
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 8G
        reservations:
          cpus: '1'
          memory: 4G
```

## License

This project is provided as-is for local AI model inference.

## References

- [Ollama Documentation](https://github.com/ollama/ollama)
- [Ollama Models Library](https://ollama.ai/library)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
