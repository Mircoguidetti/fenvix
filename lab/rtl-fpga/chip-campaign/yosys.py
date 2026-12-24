#!/home/claude/yosys-env/bin/python
"""YoWASP Yosys 0.60 with a larger stack: the default one (512 KB) runs out on deep expressions. The results do not change."""
import sys
import threading

import wasmtime
import wasmtime._ffi
import yowasp_yosys

plain = wasmtime.Config


def config():
    c = plain(); wasmtime._ffi.wasmtime_config_async_stack_size_set(c.ptr(), 600 << 20); c.max_wasm_stack = 512 << 20
    return c


wasmtime.Config = config
threading.stack_size(1 << 30)
sys.exit(yowasp_yosys.run_yosys(sys.argv[1:]))
