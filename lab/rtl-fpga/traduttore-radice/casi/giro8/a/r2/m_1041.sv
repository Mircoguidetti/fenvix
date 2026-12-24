module m_1041(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [2:11];
  always @(posedge clk) begin if (we && b[1]) m[x][z[1:0]] <= {b, a}; if (!we) m[{1'b0, x[2:0]}] <= $signed(a[3:0]); end
  always @(posedge clk) begin q0 <= m[y[2:0]]; if (we && b[1]) q1 <= m[x ^ y]; end
  assign o = m[y[2:0]];
endmodule
