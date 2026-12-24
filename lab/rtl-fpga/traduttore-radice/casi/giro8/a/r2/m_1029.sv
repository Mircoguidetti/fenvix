module m_1029(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [2:6];
  always @(posedge clk) begin m[y - 2][s] <= {b, a}; if (!we) begin m[z][z[1:0]] <= ~a; m[x ^ y] <= $signed(a[3:0]); end if (x == y) m[z] <= {b, a}; else m[y - 2] <= {b, a}; q0 <= m[z]; if (a[0]) q1 <= m[{1'b0, x[2:0]}]; end
  assign o = m[z];
endmodule
