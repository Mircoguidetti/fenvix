module m_1035(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [0:19];
  always @(negedge clk) begin if (x == y) m[8] <= {b, a}; if (we && b[1]) begin m[z] <= q1; m[x[3:1]] <= a + b; end if (a[0]) m[y - 2] <= b; else m[x[3:1]] <= a + b; end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; q1 <= {m[y - 2], b}; end
  assign o = m[q0[3:0]];
endmodule
