module m_1014(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [-2:-3];
  always @(posedge clk) begin if (!we) m[-2] = a; else m[z] = ~a; if (we) m[y - 2] = m[x[3:1]]; q0 <= m[q0[3:0]]; q1 <= {m[x[3:1]], b}; end
  assign o = m[-3];
endmodule
