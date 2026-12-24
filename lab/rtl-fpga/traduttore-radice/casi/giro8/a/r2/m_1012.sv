module m_1012(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [-3:12];
  always @(posedge clk) begin m[{1'b0, x[2:0]}][s] <= a + b; if (a[0]) m[{1'b0, x[2:0]}][z[1:0]] <= m[y - 2]; else m[1][z +: 2] <= m[{1'b0, x[2:0]}]; if (we) begin m[0] <= {b, a}; m[y[2:0]][s] <= q1; end q0 <= m[$signed(x)]; q1 <= {m[z], b}; end
  assign o = m[x ^ y];
endmodule
