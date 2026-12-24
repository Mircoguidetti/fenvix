module m_1043(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [0:0] m [0:2];
  always @(posedge clk) begin if (we) m[x] = q1; else m[{1'b0, x[2:0]}] = {b, a}; case (s) 0: m[x] = b; 1: m[x[3:1]] = {b, a}; default: ; endcase if (a[0]) m[y] = ~a; q0 <= m[q0[3:0]]; if (a[0]) q1 <= m[y[2:0]]; end
  assign o = m[y];
endmodule
