module m_1054(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [0:4];
  always @(posedge clk) begin if (a[0]) m[0] = a; m[$signed(x)] = ~a; if (a[0]) m[{1'b0, x[2:0]}][s +: 2] = a; q0 <= m[y]; if (we) q1 <= m[3]; end
  assign o = m[y[2:0]];
endmodule
