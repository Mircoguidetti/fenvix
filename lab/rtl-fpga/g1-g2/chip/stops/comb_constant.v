// round 34 (MEDIUM): an `always @*` that reads nothing never runs, so ready stays at its first value; the engine has 1
module cbc(input clk, input d, output reg ready, output reg [7:0] q);
  always @(*) ready = 1'b1;
  initial q = 0;
  always @(posedge clk) q <= {q[6:0], d};
endmodule
