module m_1015(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [6:2];
  always @(posedge clk) begin if (!we) begin m[y[2:0]] <= a + b; m[y - 2] <= m[q0[3:0]]; end if (s[1]) begin m[y][z[1:0]] <= b; m[y - 2] <= $signed(a[3:0]); end if (s[1]) m[x + 1][s] <= b; end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= {m[5], b}; end
  assign o = m[x + 1];
endmodule
