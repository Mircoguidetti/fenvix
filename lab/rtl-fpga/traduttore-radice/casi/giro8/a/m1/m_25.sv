module m_25(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [2:6];
  always @(negedge clk) begin if (x == y) m[q0[3:0]][s] <= q1; if (we && b[1]) begin m[{1'b0, x[2:0]}][z[1:0]] <= m[6]; m[x ^ y] <= a + b; end if (!we) m[$signed(x)] <= a + b; end
  always @(posedge clk) begin q0 <= m[q0[3:0]]; q1 <= m[x] + a; end
  assign o = m[x[3:1]];
endmodule
