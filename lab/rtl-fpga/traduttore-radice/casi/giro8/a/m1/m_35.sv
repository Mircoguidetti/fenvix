module m_35(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [6:-3];
  always @(posedge clk) begin case (s) 0: m[q0[3:0]][s] <= a; 1: m[$signed(x)] <= $signed(a[3:0]); default: ; endcase end
  always @(posedge clk) begin q0 <= m[3]; q1 <= {m[{1'b0, x[2:0]}], b}; end
  assign o = m[q0[3:0]];
endmodule
