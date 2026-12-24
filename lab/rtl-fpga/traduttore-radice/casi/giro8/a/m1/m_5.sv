module m_5(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [2:6];
  always @(posedge clk) begin if (!we) m[y[2:0]] <= a + b; case (s) 0: m[q0[3:0]] <= m[6]; 1: m[$signed(x)] <= a + b; default: ; endcase if (!we) begin m[y[2:0]] <= q1; m[y - 2] <= a + b; end q0 <= m[q0[3:0]]; if (s[1]) q1 <= m[x[3:1]]; end
  assign o = m[y[2:0]];
endmodule
