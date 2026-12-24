module m1(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [31:0] h, output reg [7:0] q0, q1, q2, q3, q4, q5, q6, q7);
  typedef logic signed [4:0] t5;
  t5 w0; always @* w0 = {5{a}};
  wire signed [4:0] w1 = {5{a}};
  wire [7:0] e1 = {7'd0, b};
  reg signed [15:0] x;
  always @(posedge clk) begin
    x[10] = (e > w0[4:4]) + c; q0 <= x >>> 6;
    q1 <= (e > w0[4:4]) + c;
    q2 <= (e1 > w1[4:4]) + c;
    q3[0] <= (e1 > w1[4:4]) + c; 
    q3[1] <= (e1 > a) + c;
    q3[2] <= (e1 > w1[4]) ^ c[0];
    q3[3] <= (e1 > {7'd0, a}) + c;
    q3[7:4] <= 0;
    q4 <= {7'd0, (e1 > a)};
    q5[0] <= (e1 >= a) + c; q5[1] <= (e1 < a) + c; q5[2] <= (e1 <= a) + c; q5[3] <= (e1 == a) + c; q5[4] <= (e1 != a) + c; q5[7:5] <= 0;
    q6[0] <= (e1 > a) - c; q6[1] <= c - (e1 > a); q6[7:2] <= 0;
    q7[0] <= (e1 > a) * c; q7[1] <= c + (e1 > a); q7[7:2] <= 0;
  end
endmodule
