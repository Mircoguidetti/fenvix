module m_20(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [4:0];
  always @(posedge clk) begin if (a[0]) m[y - 2] <= b; if (s[1]) m[x + 1] <= a + b; q0 <= m[z]; if (!we) q1 <= m[$signed(x)]; end
  assign o = m[x[3:1]];
endmodule
