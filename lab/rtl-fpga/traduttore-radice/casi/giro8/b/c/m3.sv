module m3(input clk, input a, input [3:0] c, input signed [7:0] e, input signed [4:0] w, input [4:0] u, output reg [15:0] q0, q1, q2, q3, q4, q5, q6, q7, q8, q9, qa, qb, qc);
  reg signed [4:0] wr; always @* wr = w;
  always @(posedge clk) begin
    q0 <= (e > w[4:4]);
    q1 <= (e > w[4]);
    q2 <= (e > a);
    q3 <= (e > u[4:4]);
    q4 <= (e > u[3:0]);
    q5 <= (e > w[3:0]);
    q6 <= (e > wr[4:4]);
    q7 <= (e > w[4:4]) + c;
    q8 <= (e > a) + c;
    q9 <= (e < w[4:4]);
    qa <= (w[4:4] > e);
    qb <= (e > {w[4]});
    qc <= (e >= $unsigned(a));
  end
endmodule
