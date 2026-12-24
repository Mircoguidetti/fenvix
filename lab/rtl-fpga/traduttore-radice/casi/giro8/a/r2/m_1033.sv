module m_1033(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [7:0];
  always @(posedge clk) begin m[0] = q1; if (x == y) begin m[x ^ y] = {b, a}; m[x + 1] = b; end if (s[1]) begin m[x ^ y][3:2] = ~a; m[x[3:1]] = b; end q0 <= m[3]; q1 <= m[x ^ y] + a; end
  assign o = m[y - 2];
endmodule
