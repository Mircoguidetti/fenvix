`define ADD(a, b) ((a) + (b))
module n1(input wire clk, output reg [15:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + `ADD(3,
     2);
endmodule
