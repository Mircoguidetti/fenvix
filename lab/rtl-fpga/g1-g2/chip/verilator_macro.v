// round 27 (external, LOW): a Verilator macro used as a value
// a Verilator built-in macro used as a value
module cv(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `SV_COV_OK;
endmodule
