module m_1053(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [-3:16];
  always @(posedge clk) begin if (we) m[q0[3:0]][6:5] <= q1; else m[x[3:1]] <= ~a; if (we && b[1]) m[z] <= a + b; q0 <= m[y[2:0]]; q1 <= {m[x + 1], b}; end
  assign o = m[1];
endmodule
