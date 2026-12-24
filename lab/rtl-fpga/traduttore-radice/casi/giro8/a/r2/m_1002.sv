module m_1002(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [19:0];
  always @(posedge clk) begin if (!we) m[q0[3:0]] <= $signed(a[3:0]); else m[y - 2] <= {b, a}; if (x == y) begin m[y - 2][31:7] <= q1; m[z][s] <= q1; end if (we) m[{1'b0, x[2:0]}] <= a + b; end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; q1 <= {m[y - 2], b}; end
  assign o = m[y[2:0]];
endmodule
