module m_6(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [0:4];
  always @(posedge clk) begin if (s[1]) m[q0[3:0]][2:2] <= ~a; else m[y[2:0]][3:0] <= $signed(a[3:0]); if (we) begin m[x + 1] <= m[q0[3:0]]; m[0] <= m[q0[3:0]]; end if (!we) m[y - 2] <= a + b; q0 <= m[z]; q1 <= {m[x + 1], b}; end
  assign o = m[y[2:0]];
endmodule
