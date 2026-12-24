module m_24(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [16:-3];
  always @(posedge clk) begin m[z] <= m[x + 1]; q0 <= m[x + 1]; q1 <= {m[-1], b}; end
  assign o = m[x[3:1]];
endmodule
