// both guards by hand, with what else each header leaves, but not HMC_W, that either header would give
`define HMC_TIMER_VH
`define HMC_WIDTH_VH
`define HMC_TIMEOUT 8'd9
`define HMC_NAME "timer"
`define HMC_ADD(a, b = 8'd1) ((a) + (b))
`define HMC_LAST (`HMC_BASE + 8'd1)
`define HMC_SAY(x) $display("%s:%0d %s", `__FILE__, `__LINE__, x)
`define HMC_W 6
