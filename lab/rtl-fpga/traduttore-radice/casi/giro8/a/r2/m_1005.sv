module m_1005(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [3:2];
  always @(posedge clk) begin if (!we) m[x[3:1]] <= ~a; else m[{1'b0, x[2:0]}] <= ~a; m[2] <= a; q0 <= m[x + 1]; q1 <= m[x[3:1]] + a; end
  assign o = m[x + 1];
endmodule
