#!/bin/bash
# ==========================================
# Sentry-V2 - Startup Script
# ==========================================

echo ""
echo "========================================================"
echo "  Starting Sentry-V2 (Scout + Watchman + Sniper)"
echo "========================================================"
echo ""

# Set Python command
PYTHON_CMD="python3"
if [ -f ".venv/bin/python" ]; then
    PYTHON_CMD=".venv/bin/python"
fi

# Check if Python is available
if ! command -v $PYTHON_CMD &> /dev/null; then
    echo "[ERROR] Python is not found in PATH!"
    read -p "Press any key to exit..."
    exit 1
fi

# Display Python version
echo "Using: $($PYTHON_CMD --version)"

# Check if Ollama is running (warning only)
if ! curl -s http://localhost:11434/api/tags &> /dev/null; then
    echo "[WARNING] Ollama AI is not running"
    echo "         Watchman will block signals until Ollama is available"
    echo ""
    echo "To enable AI:"
    echo "  1. Start Ollama service"
    echo "  2. Or run: ollama run phi4-mini"
    echo ""
    sleep 3
fi

# Create logs directory if it doesn't exist
if [ ! -d "logs" ]; then
    mkdir logs
fi

# Check for config file
if [ ! -f "binance_config.yaml" ]; then
    echo "[ERROR] Missing binance_config.yaml"
    echo "Create it from template:"
    echo "  cp binance_config_example.yaml binance_config.yaml"
    read -p "Press any key to exit..."
    exit 1
fi

# Start Sentinel V2 runner
echo "Starting Sentinel V2 engine..."
echo ""
echo "Press Ctrl+C to stop the engine"
echo "========================================================"
echo ""

$PYTHON_CMD -m sentinel_v2.main --config binance_config.yaml

read -p "Press any key to exit..."
