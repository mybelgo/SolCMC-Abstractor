python3 -m venv ambiente
source ambiente/bin/activate

wget --quiet --show-progress https://github.com/crytic/echidna/releases/download/v2.2.1/echidna-2.2.1-Linux.zip
  unzip -q echidna*.zip
  gunzip echidna.tar.gz
  tar -xf echidna.tar
  mv echidna ambiente/bin/echidna
  rm echidna*
pip install slither-analyzer

# "If you are using z3 >=4.8.16 please use solc >=0.8.14, and conversely, only use older z3 with older solc releases."
# (https://docs.soliditylang.org/en/latest/smtchecker.html)
solc-select install 0.8.13
solc-select use 0.8.13

pip install graphviz

