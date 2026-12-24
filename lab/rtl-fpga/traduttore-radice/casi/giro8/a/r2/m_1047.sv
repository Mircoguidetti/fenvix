module m_1047(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [0:1];
  always @(posedge clk) begin if (a[0]) m[q0[3:0]][3:2] <= ~a; else m[{1'b0, x[2:0]}] <= ~a; if (a[0]) m[x ^ y] <= {b, a}; if (a[0]) begin m[x] <= {b, a}; m[x + 1] <= {b, a}; end end
  always @(posedge clk) begin q0 <= m[x]; q1 <= m[x + 1] + a; end
  assign o = m[x[3:1]];
endmodule
