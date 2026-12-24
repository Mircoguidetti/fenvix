module m_7(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [2:0];
  always @(posedge clk) begin if (!we) m[x + 1] <= {b, a}; if (!we) begin m[{1'b0, x[2:0]}][32:5] <= a; m[$signed(x)] <= m[{1'b0, x[2:0]}]; end q0 <= m[{1'b0, x[2:0]}]; if (a[0]) q1 <= m[$signed(x)]; end
  assign o = m[y - 2];
endmodule
