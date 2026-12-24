module m_21(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [0:2];
  always @(posedge clk) begin m[z] <= q1; q0 <= m[1]; q1 <= m[y[2:0]] + a; end
  assign o = m[x];
endmodule
