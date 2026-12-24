module m_1050(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [9:0];
  always @(posedge clk) begin if (!we) m[y[2:0]] <= {b, a}; q0 <= m[x]; if (x == y) q1 <= m[x + 1]; end
  assign o = m[x];
endmodule
