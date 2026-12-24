module m_31(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [19:0];
  always @(posedge clk) begin case (s) 0: m[x] <= a + b; 1: m[q0[3:0]][z +: 2] <= {b, a}; default: ; endcase m[z][s] <= q1; q0 <= m[$signed(x)]; if (a[0]) q1 <= m[z]; end
  assign o = m[$signed(x)];
endmodule
