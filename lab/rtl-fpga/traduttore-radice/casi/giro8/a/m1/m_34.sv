module m_34(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [7:0];
  always @(posedge clk) begin if (x == y) m[x] = {b, a}; else m[x + 1] = b; case (s) 0: m[x[3:1]] = b; 1: m[$signed(x)] = {b, a}; default: ; endcase if (s[1]) m[x ^ y] = a; q0 <= m[{1'b0, x[2:0]}]; q1 <= m[x + 1] + a; end
  assign o = m[x + 1];
endmodule
