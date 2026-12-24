`ifndef ASRT_VH
`define ASRT_VH
`define CHECK(c, msg) if (!(c)) $display("%s:%0d: %s\n", `__FILE__, `__LINE__, msg)
`define PCHECK(c, msg) if (!(c)) $error("%s:%0d: %s\n", `__FILE__, `__LINE__, msg);
`define ACHECK(c, msg) assert property (@(posedge clk) c) else $error("%s:%0d: %s\n", `__FILE__, `__LINE__, msg);
`define MAXV 8'd200
`endif
