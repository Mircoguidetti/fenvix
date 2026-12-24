module m_1055(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [0:4];
  always @(negedge clk) begin if (x == y) m[y] <= a + b; end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; if (we && b[1]) q1 <= m[$signed(x)]; end
  assign o = m[x];
endmodule
