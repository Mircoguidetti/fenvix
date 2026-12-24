module m_1016(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [0:15];
  always @(posedge clk) begin m[x + 1] <= $signed(a[3:0]); if (we) m[$signed(x)] <= a + b; if (we) m[x + 1] <= {b, a}; end
  always @(posedge clk) begin q0 <= m[y[2:0]]; if (we) q1 <= m[x + 1]; end
  assign o = m[x ^ y];
endmodule
