`ifndef HMC_TIMER_VH
`define HMC_TIMER_VH
`define HMC_TIMEOUT 8'd9
`define HMC_NAME "timer"
`define HMC_ADD(a, b = 8'd1) ((a) + (b))
`define HMC_LAST (`HMC_BASE + 8'd1)
`define HMC_SAY(x) $display("%s:%0d %s", `__FILE__, `__LINE__, x)
`ifndef HMC_W
`define HMC_W 8
`endif
`endif
