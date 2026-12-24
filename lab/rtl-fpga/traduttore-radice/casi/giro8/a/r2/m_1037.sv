module m_1037(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [0:4];
  always @(posedge clk) begin if (we) m[z][29:25] <= a; else m[1][5:5] <= b; if (a[0]) m[x + 1][z[1:0]] <= $signed(a[3:0]); q0 <= m[x + 1]; if (we && b[1]) q1 <= m[x + 1]; end
  assign o = m[z];
endmodule
