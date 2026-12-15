#!/bin/bash
# Strumenti della fase 1 a versione fissa, fuori dal repo (S1 di docs/rtl-fpga/fase1/PROGETTO-fase1.md; nome e posto fissati da PIANO-v4.md sez. 5: ogni thread lo lancia come primo passo).
# Nessuno strumento esterno è modificato. Tutto finisce in $DEST (predefinito /home/claude/strumenti).
# Uso: bash lab/rtl-fpga/installa.sh   poi:   source $DEST/ambiente.sh
set -euo pipefail
DEST=${DEST:-/home/claude/strumenti}
mkdir -p "$DEST/dl" "$DEST/inst/lib" "$DEST/inst/bin" "$DEST/finti"
cd "$DEST"

scarica() { # url file sha256
  [ -f "dl/$2" ] || curl -sSfL -o "dl/$2" "$1"
  echo "$3  dl/$2" | sha256sum -c -
}

# CIRCT firtool-1.165.0 precompilato (circt-verilog, circt-opt, firtool)
scarica https://github.com/llvm/circt/releases/download/firtool-1.165.0/circt-full-shared-linux-x64.tar.gz \
  circt.tar.gz 9ffa53e8159eee87b5aa81e67cd0de8e2efcb614359cab9fed9f454e0dd46ca6
[ -x circt/bin/circt-verilog ] || { mkdir -p circt && tar xzf dl/circt.tar.gz -C circt --strip-components=1; }

# Python isolato: KaHyPar e z3-solver (solo pacchetti già compilati)
[ -x venv/bin/python ] || python3 -m venv venv
venv/bin/pip -q install --only-binary :all: kahypar==1.3.7 z3-solver==4.13.4.0
# CIRCT cerca libz3.so.4: la libreria del pacchetto z3-solver, copiata con quel nome
cp "$(find venv -name 'libz3.so' | head -1)" inst/lib/libz3.so.4

# Configurazione ufficiale di KaHyPar (non è nel pacchetto pip)
scarica https://raw.githubusercontent.com/kahypar/kahypar/v1.3.7/config/km1_kKaHyPar_sea20.ini \
  km1_kKaHyPar_sea20.ini fcac49bf0ba547cabee11f0cdb67a45ac402531a18547db65562afdb810c6466

# flex 2.6.4 da sorgente (serve a compilare Verilator)
scarica https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz \
  flex.tar.gz e87aae032bf07c26f85ac0ed3250998c37621d95f8bd748b31f15b33c45ee995
if [ ! -x inst/bin/flex ]; then
  tar xzf dl/flex.tar.gz && (cd flex-2.6.4 && ./configure -q --prefix="$DEST/inst" && make -s -j"$(nproc)" && make -s install)
fi

# help2man finto: Verilator lo usa solo per le pagine man, che non servono
cat > finti/help2man <<'EOS'
#!/bin/sh
while [ $# -gt 0 ]; do [ "$1" = "-o" ] && : > "$2"; shift; done
EOS
chmod +x finti/help2man

# Verilator v5.054 da sorgente
export PATH="$DEST/inst/bin:$PATH:$DEST/finti"
if [ ! -x inst/bin/verilator ]; then
  [ -d src-verilator ] || git clone -q --depth 1 -b v5.054 https://github.com/verilator/verilator src-verilator
  test "$(git -C src-verilator rev-parse HEAD)" = bbb60a403932a9f695cb6ff001ceb73de6ad9234
  (cd src-verilator && autoconf && ./configure --prefix="$DEST/inst" && make -j"$(nproc)" && make install)
fi

# PicoRV32 a commit fisso
[ -d src-picorv32 ] || git clone -q https://github.com/YosysHQ/picorv32 src-picorv32
git -C src-picorv32 checkout -q ef203c2b0a3fb793280f5114941416c425c5b461

cat > ambiente.sh <<EOS
export PATH="$DEST/inst/bin:$DEST/circt/bin:\$PATH"
export LD_LIBRARY_PATH="$DEST/inst/lib\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
export FNX_STRUMENTI="$DEST"
export FNX_KAHYPAR_INI="$DEST/dl/km1_kKaHyPar_sea20.ini"
EOS
source ambiente.sh
circt-verilog --version | grep -E "CIRCT|slang"
verilator --version
venv/bin/python -c "import kahypar; print('kahypar ok')"
clang --print-targets | grep -q riscv32 && echo "clang riscv32 ok"
