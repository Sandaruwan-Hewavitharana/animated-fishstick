#!/bin/bash
# ==========================================
# Sentry-V2 - Setup Script
# ==========================================

echo ""
echo "========================================================"
echo "  Sentry-V2 (Scout + Watchman + Sniper) - Linux Setup"
echo "========================================================"
echo ""

PYTHON_CMD="python3"
if [ -f ".venv/bin/python" ]; then
    PYTHON_CMD=".venv/bin/python"
fi

# Check if Python is installed
echo "[1/5] Checking Python installation..."
if ! command -v python3 &> /dev/null; then
    echo "[ERROR] Python is not installed or not in PATH!"
    echo ""
    echo "Please install Python 3.12+ using:"
    echo "  sudo apt update"
    echo "  sudo apt install python3 python3-pip python3-venv"
    read -p "Press any key to exit..."
    exit 1
fi
python3 --version
echo "[OK] Python is installed"
echo ""

# Check if pip is available
echo "[2/5] Checking pip..."
if ! command -v pip3 &> /dev/null && ! python3 -m pip --version &> /dev/null; then
    echo "[ERROR] pip is not available!"
    echo "Try: sudo apt install python3-pip"
    read -p "Press any key to exit..."
    exit 1
fi
echo "[OK] pip is available"
echo ""

# Create virtual environment (optional but recommended)
echo "[3/5] Creating virtual environment (optional, press Ctrl+C to skip)..."
sleep 3
if [ ! -d ".venv" ]; then
    python3 -m venv .venv
    echo "[OK] Virtual environment created: .venv"
    echo ""
    echo "To activate it, run: source .venv/bin/activate"
    echo ""
else
    echo "[OK] Virtual environment already exists"
    echo ""
fi

if [ -f ".venv/bin/python" ]; then
    PYTHON_CMD=".venv/bin/python"
fi

# Install dependencies
echo "[4/5] Installing Python dependencies..."
echo "This may take a few minutes..."
echo ""
$PYTHON_CMD -m pip install -r binance_requirements.txt
if [ $? -ne 0 ]; then
    echo "[ERROR] Failed to install dependencies!"
    read -p "Press any key to exit..."
    exit 1
fi
echo "[OK] All dependencies installed"
echo ""

# Create logs directory
echo "[5/5] Creating runtime directories..."
if [ ! -d "logs" ]; then
    mkdir logs
fi
echo "[OK] Runtime directories ready"
echo ""

# Check Ollama
echo "========================================================"
echo "  Checking Ollama AI (optional)"
echo "========================================================"
echo ""
if ! curl -s http://localhost:11434/api/tags &> /dev/null; then
    echo "[WARNING] Ollama is not running or not installed"
    echo ""
    echo "To install Ollama:"
    echo "1. Run: curl -fsSL https://ollama.com/install.sh | sh"
    echo "2. Start the service: sudo systemctl start ollama"
    echo "3. Download the model: ollama run phi4-mini"
    echo ""
    echo "Note: The bot can run, but Watchman will reject when AI check fails"
else
    echo "[OK] Ollama is running!"
    echo ""
    echo "To download the AI model, run:"
    echo "  ollama run phi4-mini"
fi
echo ""

# Configuration check
echo "========================================================"
echo "  Configuration Setup"
echo "========================================================"
echo ""
if [ ! -f "binance_config.yaml" ]; then
    echo "[ACTION REQUIRED] Create your binance_config.yaml file:"
    echo ""
    echo "1. Copy binance_config_example.yaml to binance_config.yaml"
    echo "   Command: cp binance_config_example.yaml binance_config.yaml"
    echo ""
    echo "2. Edit binance_config.yaml with your editor:"
    echo "   Command: nano binance_config.yaml"
    echo "   Or: gedit binance_config.yaml"
    echo ""
    echo "3. Fill your Binance API key and secret in the binance section"
    echo ""
    echo "4. Keep risk.dry_run: true for first launch"
    echo ""
    read -p "Create config now? (y/n): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cp binance_config_example.yaml binance_config.yaml
        echo "[OK] binance_config.yaml created!"
        echo ""
        echo "Opening binance_config.yaml in editor..."
        sleep 2
        # Try to open with available editors
        if command -v nano &> /dev/null; then
            nano binance_config.yaml
        elif command -v gedit &> /dev/null; then
            gedit binance_config.yaml &
        elif command -v vim &> /dev/null; then
            vim binance_config.yaml
        else
            echo "No text editor found. Please edit manually:"
            echo "  nano binance_config.yaml"
        fi
    fi
else
    echo "[OK] Configuration file exists: binance_config.yaml"
    echo ""
    echo "To edit configuration, run: nano binance_config.yaml"
fi
echo ""

echo "========================================================"
echo "  Setup Complete!"
echo "========================================================"
echo ""
echo "Next steps:"
echo "  1. Validate config: python3 validate_config.py"
echo "  2. Start Ollama: ollama run phi4-mini"
echo "  3. Start Sentry-V2: ./start_binance_bridge.sh"
echo "  4. Monitor runtime: python3 monitor_bridge.py"
echo ""
echo "For testing one cycle:"
echo "  - Run: python3 -m sentinel_v2.main --config binance_config.yaml --once"
echo ""

read -p "Press any key to exit..."
