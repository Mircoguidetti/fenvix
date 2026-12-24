module m4(input clk, input a, input [3:0] c, input signed [7:0] e, output reg [7:0] q1);
  typedef logic signed [4:0] t5;
  t5 w0; always @* w0 = {5{a}};
  always @(posedge clk) q1 <= (e > w0[4:4]) + c;
endmodule
