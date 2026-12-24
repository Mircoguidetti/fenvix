module m_28(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [15:0];
  always @(posedge clk) begin if (we) m[x] = b; if (we && b[1]) m[8][s] = ~a; else m[x] = ~a; q0 <= m[y]; if (!we) q1 <= m[z]; end
  assign o = m[z];
endmodule
