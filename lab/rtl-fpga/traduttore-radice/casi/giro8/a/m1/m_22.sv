module m_22(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [0:19];
  always @(posedge clk) begin case (s) 0: m[x[3:1]] <= a + b; 1: m[x + 1] <= a + b; default: ; endcase if (x == y) m[{1'b0, x[2:0]}][s] <= a + b; if (x == y) m[x[3:1]] <= q1; else m[17] <= b; end
  always @(posedge clk) begin q0 <= m[x + 1]; q1 <= {m[x ^ y], b}; end
  assign o = m[19];
endmodule
