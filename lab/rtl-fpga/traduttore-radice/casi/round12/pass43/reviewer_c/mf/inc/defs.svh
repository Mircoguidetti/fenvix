`ifndef DEFS_SVH
`define DEFS_SVH
`define DW 16
`define FFARN(q, d, r=0) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= r; else q <= d;
`define PKT_T(w) struct packed { logic v; logic [w-1:0] d; }
`endif
