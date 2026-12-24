module m_1059(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [4:2];
  always @(posedge clk) begin if (a[0]) m[x][z +: 2] <= a + b; if (s[1]) m[z] <= m[$signed(x)]; if (s[1]) m[y] <= a; end
  always @(posedge clk) begin q0 <= m[{1'b0, x[2:0]}]; q1 <= {m[x ^ y], b}; end
  assign o = m[2];
endmodule
