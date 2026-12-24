module m_1021(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [-3:-2];
  always @(negedge clk) begin if (s[1]) m[x ^ y] <= ~a; if (!we) m[x[3:1]][z[1:0]] <= m[x]; case (s) 0: m[y][s] <= q1; 1: m[z][2:1] <= a; default: ; endcase end
  always @(posedge clk) begin q0 <= m[y - 2]; q1 <= m[y[2:0]] + a; end
  assign o = m[x ^ y];
endmodule
