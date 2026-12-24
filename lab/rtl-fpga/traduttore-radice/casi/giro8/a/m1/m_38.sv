module m_38(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [16:-3];
  always @(posedge clk) begin if (x == y) m[x][z[1:0]] <= $signed(a[3:0]); m[x][s] <= a; q0 <= m[y[2:0]]; q1 <= m[$signed(x)] + a; end
  assign o = m[x + 1];
endmodule
