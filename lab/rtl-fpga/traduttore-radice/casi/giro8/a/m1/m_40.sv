module m_40(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [0:1];
  always @(posedge clk) begin if (s[1]) m[z] <= a + b; if (!we) m[x + 1][s] <= ~a; else m[z] <= q1; q0 <= m[x ^ y]; if (!we) q1 <= m[z]; end
  assign o = m[x[3:1]];
endmodule
