module m_1057(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [-3:12];
  always @(posedge clk) begin case (s) 0: m[x] <= ~a; 1: m[x ^ y][3:1] <= $signed(a[3:0]); default: ; endcase end
  always @(posedge clk) begin q0 <= m[y]; q1 <= m[q0[3:0]] + a; end
  assign o = m[z];
endmodule
