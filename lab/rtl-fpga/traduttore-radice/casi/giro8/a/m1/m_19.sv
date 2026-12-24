module m_19(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [7:0];
  always @(negedge clk) begin if (we) m[x + 1][31:21] <= ~a; m[y[2:0]][20:4] <= $signed(a[3:0]); if (!we) begin m[x[3:1]] <= a; m[y - 2] <= m[y]; end end
  always @(posedge clk) begin q0 <= m[z]; if (we && b[1]) q1 <= m[y]; end
  assign o = m[x[3:1]];
endmodule
