module m_1(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [19:0];
  always @(posedge clk) begin if (x == y) m[q0[3:0]][s] <= a + b; if (s[1]) m[x[3:1]] <= b; end
  always @(posedge clk) begin q0 <= m[x]; q1 <= {m[x], b}; end
  assign o = m[q0[3:0]];
endmodule
