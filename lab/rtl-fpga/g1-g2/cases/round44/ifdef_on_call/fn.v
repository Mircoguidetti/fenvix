// an `ifdef on a macro call (round 28: genera.py stopped; now the wrapper stops only if the tested name is defined)
// the tested name is made by a function-like macro that pastes its argument
`define USE(x) USE_``x
`define OPZ `ifdef `USE(FAST) 8'd2 `else 8'd1 `endif
module fn(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ;
endmodule
