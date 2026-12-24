module m9(input clk, input [7:0] d, input [7:0] g, output reg [3:0] q0, q1, q2, output reg q3, q4, output reg [7:0] q5);
  typedef logic signed [7:0] t8;
  wire t8 w = d; wire t8 v = g;
  always @(posedge clk) begin
    q0 <= w[7:4] >>> 1;
    q1 <= w[7:4] / (w[3:0] | 4'd1);
    q2 <= w[7:4] % {1'b1, g[2:0]};
    q3 <= w[7:4] <= v[3:0];
    q4 <= w[7] < v[6:3];
    q5 <= w[7:4] * v[3:0];
  end
endmodule
