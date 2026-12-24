module m_1008(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [2:0];
  always @(posedge clk) begin m[{1'b0, x[2:0]}][s] <= a; if (a[0]) m[q0[3:0]] <= a; q0 <= m[x[3:1]]; q1 <= m[y - 2] + a; end
  assign o = m[1];
endmodule
