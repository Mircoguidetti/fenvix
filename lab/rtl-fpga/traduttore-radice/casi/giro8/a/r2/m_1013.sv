module m_1013(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [0:0] m [0:2];
  always @(posedge clk) begin m[x ^ y] <= ~a; m[y - 2] <= b; m[{1'b0, x[2:0]}] <= $signed(a[3:0]); end
  always @(posedge clk) begin q0 <= m[z]; if (we) q1 <= m[x ^ y]; end
  assign o = m[x + 1];
endmodule
