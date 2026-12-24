module m_1046(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [7:0];
  always @(posedge clk) begin if (x == y) m[y][z[1:0]] <= a + b; if (we) m[y - 2][s +: 2] <= a + b; else m[1] <= {b, a}; q0 <= m[y - 2]; q1 <= {m[y[2:0]], b}; end
  assign o = m[{1'b0, x[2:0]}];
endmodule
