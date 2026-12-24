module m_39(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [-3:12];
  always @(posedge clk) begin if (we && b[1]) m[x + 1] <= {b, a}; else m[$signed(x)][z +: 2] <= {b, a}; if (x == y) m[q0[3:0]] <= q1; m[{1'b0, x[2:0]}][s] <= a + b; end
  always @(posedge clk) begin q0 <= m[z]; q1 <= {m[q0[3:0]], b}; end
  assign o = m[z];
endmodule
