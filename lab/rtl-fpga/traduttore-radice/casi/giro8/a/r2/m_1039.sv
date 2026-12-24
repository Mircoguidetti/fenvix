module m_1039(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [-3:12];
  always @(posedge clk) begin m[y - 2] <= ~a; if (a[0]) m[x[3:1]] <= ~a; if (x == y) m[$signed(x)][s +: 2] <= {b, a}; else m[{1'b0, x[2:0]}][s] <= $signed(a[3:0]); q0 <= m[6]; q1 <= m[y] + a; end
  assign o = m[x[3:1]];
endmodule
