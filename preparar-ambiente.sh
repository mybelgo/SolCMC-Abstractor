#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

SOLC=0.8.38
ECHIDNA=2.4.0
Z3=5.4.1.0

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)  solc_bin=solc-static-linux;     echidna_os=x86_64-linux ;;
    Linux-aarch64) solc_bin=solc-static-linux-arm; echidna_os=aarch64-linux ;;
    Darwin-x86_64) solc_bin=solc-macos;            echidna_os=x86_64-macos ;;
    Darwin-arm64)  solc_bin=solc-macos;            echidna_os=aarch64-macos ;;
    *) echo "Sistema no soportado: $(uname -s) $(uname -m)"; exit 1 ;;
esac

# Sin python3-venv (Debian/Ubuntu) no hay ensurepip.
if ! command -v dot >/dev/null || ! command -v curl >/dev/null || ! python3 -c "import ensurepip" 2>/dev/null; then
    if [ "$(uname -s)" = Darwin ]; then
        brew install graphviz
    elif command -v apt-get >/dev/null; then
        sudo apt-get install -y graphviz curl python3-venv
    else
        echo "Instalar a mano: graphviz (comando dot), curl y python3-venv"; exit 1
    fi
fi

python3 -m venv ambiente
source ambiente/bin/activate

# solc usa el z3 del PATH.
pip install slither-analyzer graphviz "z3-solver==$Z3"

rm -f ambiente/bin/echidna
curl -fsSL "https://github.com/crytic/echidna/releases/download/v$ECHIDNA/echidna-$ECHIDNA-$echidna_os.tar.gz" \
    | tar -xz -C ambiente/bin echidna

curl -fsSL "https://github.com/ethereum/solidity/releases/download/v$SOLC/$solc_bin" -o "ambiente/bin/solc-$SOLC"
chmod +x "ambiente/bin/solc-$SOLC"
ln -sf "solc-$SOLC" ambiente/bin/solc

echo
solc --version | tail -1
z3 --version
echidna --version

