#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

SOLC=0.8.23
ECHIDNA=2.4.0
# En Linux, solc 0.8.23 carga libz3.so.4.12 en tiempo de ejecución (el z3 integrado en macOS es 4.12.1).
Z3_LINUX=4.12.1.0
Z3_LINUX_SONAME=libz3.so.4.12

case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)  solc_bin=solc-static-linux; echidna_os=x86_64-linux ;;
    Darwin-x86_64) solc_bin=solc-macos;        echidna_os=x86_64-macos ;;
    Darwin-arm64)  solc_bin=solc-macos;        echidna_os=aarch64-macos ;;
    *) echo "Sistema no soportado: $(uname -s) $(uname -m) (no hay binario oficial de solc $SOLC)"; exit 1 ;;
esac

if [ "$(uname -s)-$(uname -m)" = Darwin-arm64 ] && ! arch -x86_64 /usr/bin/true 2>/dev/null; then
    echo "Falta Rosetta 2: softwareupdate --install-rosetta --agree-to-license"; exit 1
fi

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

pip install slither-analyzer graphviz

# En macOS, solc trae z3 integrado. En Linux lo busca como biblioteca:
# scripts/correr-comun.sh agrega ambiente/lib a LD_LIBRARY_PATH.
if [ "$(uname -s)" = Linux ]; then
    pip install "z3-solver==$Z3_LINUX"
    libz3=$(python3 -c "import os, z3; print(os.path.join(os.path.dirname(z3.__file__), 'lib', 'libz3.so'))")
    ln -sf "$libz3" "ambiente/lib/$Z3_LINUX_SONAME"
fi

rm -f ambiente/bin/echidna
curl -fsSL "https://github.com/crytic/echidna/releases/download/v$ECHIDNA/echidna-$ECHIDNA-$echidna_os.tar.gz" \
    | tar -xz -C ambiente/bin echidna

curl -fsSL "https://github.com/ethereum/solidity/releases/download/v$SOLC/$solc_bin" -o "ambiente/bin/solc-$SOLC"
chmod +x "ambiente/bin/solc-$SOLC"
ln -sf "solc-$SOLC" ambiente/bin/solc

echo
solc --version | tail -1
echidna --version
