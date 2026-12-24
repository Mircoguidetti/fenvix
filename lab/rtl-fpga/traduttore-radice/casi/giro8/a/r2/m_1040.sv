module m_1040(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [16:-3];
  always @(negedge clk) begin if (s[1]) m[x + 1][z[1:0]] <= b; if (we && b[1]) begin m[y - 2] <= m[x ^ y]; m[{1'b0, x[2:0]}] <= a; end if (s[1]) m[12][z[1:0]] <= m[z]; end
  always @(posedge clk) begin q0 <= m[{1'b0, x[2:0]}]; if (x == y) q1 <= m[{1'b0, x[2:0]}]; end
  assign o = m[q0[3:0]];
endmodule
