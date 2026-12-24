module m_13(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [0:7];
  always @(posedge clk) begin if (x == y) m[y] <= a; if (we) m[x[3:1]] <= m[5]; else m[y[2:0]] <= q1; if (we && b[1]) m[y][8:3] <= {b, a}; q0 <= m[q0[3:0]]; q1 <= {m[y - 2], b}; end
  assign o = m[y - 2];
endmodule
