module m_23(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [0:7];
  always @(posedge clk) begin if (a[0]) m[x + 1] <= a; if (x == y) m[x ^ y] <= a; else m[$signed(x)][s] <= b; if (!we) begin m[y] <= m[x ^ y]; m[x + 1][z[1:0]] <= ~a; end q0 <= m[x[3:1]]; if (a[0]) q1 <= m[x[3:1]]; end
  assign o = m[x];
endmodule
