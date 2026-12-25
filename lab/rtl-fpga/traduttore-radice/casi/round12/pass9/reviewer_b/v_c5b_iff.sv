module t(input clk, input [2:0] e, input [7:0] d, output reg [7:0] q, r);
  always @(posedge clk iff e[0]) q <= d;
  always @(posedge clk iff e[1]) r <= d ^ q;
endmodule
