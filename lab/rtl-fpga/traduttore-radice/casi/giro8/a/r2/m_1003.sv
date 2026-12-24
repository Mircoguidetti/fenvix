module m_1003(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [0:15];
  always @(posedge clk) begin if (!we) begin m[y[2:0]][19:12] <= a; m[q0[3:0]] <= a + b; end m[x[3:1]][s +: 2] <= a; if (s[1]) m[z][27:19] <= $signed(a[3:0]); else m[x ^ y] <= a + b; q0 <= m[x]; q1 <= m[9] + a; end
  assign o = m[{1'b0, x[2:0]}];
endmodule
