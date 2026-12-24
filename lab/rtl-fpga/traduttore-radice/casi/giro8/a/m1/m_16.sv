module m_16(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [7:0];
  always @(negedge clk) begin m[y[2:0]][s] <= $signed(a[3:0]); if (!we) begin m[x + 1] <= a; m[z] <= {b, a}; end end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; if (!we) q1 <= m[x + 1]; end
  assign o = m[q0[3:0]];
endmodule
