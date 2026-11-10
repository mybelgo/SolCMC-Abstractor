#!/bin/bash

python3 -m venv ambiente
source ambiente/bin/activate

# Echidna vía Homebrew
if command -v brew >/dev/null 2>&1; then
    echo "Installing Echidna via Homebrew..."
    brew install echidna
    ln -sf $(which echidna) ambiente/bin/echidna
else
    echo "Homebrew not found. Please install Homebrew first or download Echidna manually."
    exit 1
fi

pip install slither-analyzer graphviz py-solc-x

curl -L https://github.com/ethereum/solidity/releases/download/v0.8.13/solc-macos -o ambiente/bin/solc-0.8.13
chmod +x ambiente/bin/solc-0.8.13
ln -sf solc-0.8.13 ambiente/bin/solc

