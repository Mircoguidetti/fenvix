module m_1018(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [0:9];
  always @(posedge clk) begin m[4][30:3] = {b, a}; case (s) 0: m[x] = a; 1: m[x[3:1]] = q1; default: ; endcase if (x == y) m[x ^ y] = a + b; else m[q0[3:0]] = a + b; q0 <= m[y]; if (!we) q1 <= m[y]; end
  assign o = m[{1'b0, x[2:0]}];
endmodule
