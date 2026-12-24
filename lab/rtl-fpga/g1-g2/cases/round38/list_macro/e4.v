`define FIRST "T",
module sub #(parameter A = 8'd1, parameter B = 8'd2) (input clk, output reg [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= q + A[7:0] + B[7:0];
endmodule
module e4(input clk, output [7:0] q);
  sub #(`FIRST 8'd8) u(.clk(clk), .q(q));
endmodule
