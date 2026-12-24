module m_1006(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [0:0] m [0:7];
  always @(posedge clk) begin m[{1'b0, x[2:0]}] <= q1; if (s[1]) m[$signed(x)] <= m[2]; if (x == y) m[$signed(x)] <= q1; else m[x] <= {b, a}; end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= {m[x[3:1]], b}; end
  assign o = m[y - 2];
endmodule
