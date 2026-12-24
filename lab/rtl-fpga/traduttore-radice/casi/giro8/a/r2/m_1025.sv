module m_1025(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [0:2];
  always @(posedge clk) begin if (s[1]) m[$signed(x)] <= a + b; case (s) 0: m[y] <= b; 1: m[y - 2] <= m[y[2:0]]; default: ; endcase if (x == y) begin m[{1'b0, x[2:0]}] <= q1; m[$signed(x)][32:28] <= q1; end end
  always @(posedge clk) begin q0 <= m[z]; if (s[1]) q1 <= m[y[2:0]]; end
  assign o = m[1];
endmodule
