module m_1042(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [16:-3];
  always @(negedge clk) begin if (we && b[1]) m[{1'b0, x[2:0]}] <= q1; else m[16] <= a; if (!we) m[x + 1] <= ~a; m[{1'b0, x[2:0]}] <= ~a; end
  always @(posedge clk) begin q0 <= m[y]; if (s[1]) q1 <= m[z]; end
  assign o = m[$signed(x)];
endmodule
