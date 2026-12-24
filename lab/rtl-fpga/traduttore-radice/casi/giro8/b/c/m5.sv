module m5(input clk, input a, input [3:0] c, input signed [7:0] e, input [7:0] d, output reg [7:0] q0, q1, q2, q3, q4, q5, q6);
  typedef logic signed [4:0] t5; typedef logic [4:0] u5; typedef reg signed [4:0] r5;
  t5 w0; always @* w0 = d[4:0];
  u5 w1; always @* w1 = d[4:0];
  logic signed [4:0] w2; always @* w2 = d[4:0];
  r5 w3; always @* w3 = d[4:0];
  wire t5 w4 = d[4:0];
  always @(posedge clk) begin q0 <= (e > w0[4:4]); q1 <= (e > w1[4:4]); q2 <= (e > w2[4:4]); q3 <= (e > w3[4:4]); q4 <= (e > w4[4:4]); q5 <= (e > w0[3:0]); q6 <= (e > w0[4]); end
endmodule
