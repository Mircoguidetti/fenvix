module m_1023(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [-3:16];
  always @(posedge clk) begin if (x == y) m[x ^ y][4:0] <= m[x[3:1]]; end
  always @(posedge clk) begin q0 <= m[x ^ y]; if (we && b[1]) q1 <= m[x[3:1]]; end
  assign o = m[x + 1];
endmodule
