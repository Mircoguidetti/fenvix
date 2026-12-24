module m_1045(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [-3:12];
  always @(posedge clk) begin m[x] <= ~a; m[y[2:0]] <= ~a; if (we) begin m[y] <= a + b; m[x ^ y][s] <= a + b; end q0 <= m[y]; q1 <= {m[0], b}; end
  assign o = m[y];
endmodule
