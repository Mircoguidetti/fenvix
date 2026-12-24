#!/bin/bash
# What the build scripts of the kit see of Vivado: the version, and the files that build_all.tcl and encrypt.tcl leave.
[ "$1" = -version ] && { echo "vivado v2025.2 (64-bit)"; exit 0; }
[[ " $* " == *" build_all.tcl "* ]] || exit 1
B=$CL_DIR/build; mkdir -p "$B/src_post_encryption"; cp "$CL_DIR"/design/* "$B/src_post_encryption/"
if [ "$ENCRYPT" = 1 ]; then for f in "$B"/src_post_encryption/*.{v,sv,vh,inc}; do [ -e "$f" ] && printf '`pragma protect begin_protected\nAAAA\n`pragma protect end_protected\n' > "$f"; done; fi
head -c 300000 /dev/urandom > "$B/checkpoints/$CL.$BUILD_TAG.post_route${FAKE_VIOLATED:+.VIOLATED}.dcp"
echo probes > "$B/checkpoints/$BUILD_TAG.debug_probes.ltx"
