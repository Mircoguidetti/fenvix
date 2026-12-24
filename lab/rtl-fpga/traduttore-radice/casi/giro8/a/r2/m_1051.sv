module m_1051(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [2:9];
  always @(posedge clk) begin case (s) 0: m[q0[3:0]][z[1:0]] <= a; 1: m[x][1:1] <= {b, a}; default: ; endcase end
  always @(posedge clk) begin q0 <= m[x[3:1]]; if (!we) q1 <= m[x ^ y]; end
  assign o = m[{1'b0, x[2:0]}];
endmodule
