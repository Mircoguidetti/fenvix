module w8(input clk, input s, input [31:0] x, y, input [7:0] d, input [3:0] r, output [7:0] q);
  logic [7:0] m [16];
  always_ff @(posedge clk) m[{y[3:0],x[3:0]}] <= d;
  assign q = m[r];
endmodule
