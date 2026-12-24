module m_1022(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [6:-3];
  always @(posedge clk) begin if (s[1]) begin m[z] <= a; m[x + 1] <= {b, a}; end if (x == y) m[$signed(x)] <= $signed(a[3:0]); q0 <= m[x]; q1 <= m[q0[3:0]] + a; end
  assign o = m[x ^ y];
endmodule
