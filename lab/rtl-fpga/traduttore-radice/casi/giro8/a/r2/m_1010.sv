module m_1010(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [4:0];
  always @(posedge clk) begin case (s) 0: m[y] <= $signed(a[3:0]); 1: m[1] <= {b, a}; default: ; endcase q0 <= m[x ^ y]; q1 <= m[x ^ y] + a; end
  assign o = m[x];
endmodule
