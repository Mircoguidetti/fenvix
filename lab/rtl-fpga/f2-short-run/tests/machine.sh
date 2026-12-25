# Tests only: what on_machine.sh finds on the fake machine. Sourced by it after limits.sh ($FNX_TEST). $M: folder with the state of the fake FPGA.
# The files that touch the kernel (prepare_machine.sh) are replaced here, after the check of their sha256: the container of the tests must not change.
M=$FAKE_AWS/fpga; mkdir -p "$M"; export M
[ -n "${REAL_SDK:-}" ] || get_sdk() { [ ! -e "$M/no_network" ] || { echo "fatal: unable to access github.com"; return 1; }; ln -sfn "$AWS_FPGA" "$A"; }
[ -n "${REAL_SDK:-}" ] || build_tools() { :; }                                                      # already built in $AWS_FPGA
xdma_driver() { touch "$M/xdma_ok"; }
TOOLS=$FAKE_TOOLS; MEASURE=$FAKE_TOOLS/misura; BARRIERS=20; BARRIER_ARGS="8 20"; HUGE=$M/huge; NODES=$M/nodes; RINGS=$M/rings
mkdir -p "$NODES/node0"; echo 0-23 > "$NODES/node0/cpulist"; echo 8 > "$HUGE"
cat > "$LAB/exchange-shell/host/prepare_machine.sh" <<'P'
[ ! -e "$M/no_pages" ] || { echo "node0: 9 huge pages of 2 MiB"; echo "ERROR: node0: 3 huge pages of 9, memory is fragmented; do it right after boot" >&2; exit 1; }
mkdir -p "$1"; echo "node0: 9 huge pages of 2 MiB"; echo "rings in $1"
P
[ -z "${MACHINE_EXTRA:-}" ] || eval "$MACHINE_EXTRA"
