module m_1031(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [19:0];
  always @(posedge clk) begin m[z] <= m[y]; q0 <= m[y]; q1 <= m[x] + a; end
  assign o = m[y];
endmodule
