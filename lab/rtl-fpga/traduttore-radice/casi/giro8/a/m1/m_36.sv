module m_36(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [4:0];
  always @(posedge clk) begin if (!we) begin m[x + 1] <= $signed(a[3:0]); m[y[2:0]][s] <= {b, a}; end if (!we) m[x + 1] <= ~a; if (s[1]) m[4][s +: 2] <= ~a; q0 <= m[x[3:1]]; q1 <= {m[x + 1], b}; end
  assign o = m[z];
endmodule
