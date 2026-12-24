module m_1032(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [12:-3];
  always @(posedge clk) begin if (we) m[$signed(x)] <= a; if (!we) m[q0[3:0]] <= a; q0 <= m[x + 1]; q1 <= m[q0[3:0]] + a; end
  assign o = m[x[3:1]];
endmodule
