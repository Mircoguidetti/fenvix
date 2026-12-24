module m_15(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [11:2];
  always @(posedge clk) begin if (!we) begin m[y] <= q1; m[y] <= a + b; end m[y - 2][s +: 2] <= m[z]; m[x + 1] <= a; q0 <= m[5]; if (s[1]) q1 <= m[y]; end
  assign o = m[y[2:0]];
endmodule
