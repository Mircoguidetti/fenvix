module m_1011(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [19:0];
  always @(posedge clk) begin if (s[1]) m[x + 1][s] <= b; if (we && b[1]) m[x + 1] <= $signed(a[3:0]); else m[x ^ y] <= $signed(a[3:0]); case (s) 0: m[x ^ y][5:4] <= a; 1: m[x + 1] <= $signed(a[3:0]); default: ; endcase q0 <= m[19]; q1 <= m[y - 2] + a; end
  assign o = m[x ^ y];
endmodule
