module m_33(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [2:0];
  always @(posedge clk) begin if (s[1]) m[z] = q1; if (a[0]) m[z][s +: 2] = m[q0[3:0]]; case (s) 0: m[x] = ~a; 1: m[0][z +: 2] = ~a; default: ; endcase q0 <= m[z]; if (a[0]) q1 <= m[x[3:1]]; end
  assign o = m[0];
endmodule
