// round 28 (external, LOW: a Verilator macro tested with ifdef and used as a value)
// a Verilator macro tested with `ifdef and used as a value
module cv(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef SV_COV_OK
  always @(posedge clk) q <= d + `SV_COV_OK;
`else
  always @(posedge clk) q <= d;
`endif
endmodule
