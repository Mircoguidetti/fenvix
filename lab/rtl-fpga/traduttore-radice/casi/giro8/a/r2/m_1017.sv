module m_1017(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [6:-3];
  always @(posedge clk) begin if (we && b[1]) m[y] <= b; end
  always @(posedge clk) begin q0 <= m[y]; q1 <= m[$signed(x)] + a; end
  assign o = m[x ^ y];
endmodule
