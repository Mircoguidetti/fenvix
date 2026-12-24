module m_1049(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [4:-3];
  always @(posedge clk) begin case (s) 0: m[z] <= a + b; 1: m[x ^ y] <= q1; default: ; endcase end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; if (x == y) q1 <= m[y]; end
  assign o = m[3];
endmodule
