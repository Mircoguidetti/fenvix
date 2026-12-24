module m7(input clk, input signed [7:0] e, f, input [7:0] d, input [2:0] i, output reg [7:0] q0, q1, q2, q3, q4, q5, q6, q7, q8, q9);
  typedef logic signed [7:0] t8;
  wire t8 w0 = d;
  t8 m [0:7]; always @(posedge clk) m[i] <= e;
  always @(posedge clk) begin
    q0 <= (w0[3:0] < f[3:0]);
    q1 <= w0[3:0];
    q2 <= {{4{1'b0}}, w0[7:4]} + w0[3:0];
    q3 <= w0[7:4] >>> 1;
    q4 <= w0[7:4] / 3;
    q5 <= w0[7:4] % 3;
    q6 <= (w0[7:4] > w0[3:0]);
    q7 <= (w0[7:4] < 5);
    q8 <= w0[7:4] == e;
    q9 <= m[i][3:0] > w0[3:0];
  end
endmodule
