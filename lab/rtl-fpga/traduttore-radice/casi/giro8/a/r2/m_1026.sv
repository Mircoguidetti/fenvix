module m_1026(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [0:15];
  always @(posedge clk) begin if (s[1]) m[z] <= {b, a}; case (s) 0: m[$signed(x)][z[1:0]] <= q1; 1: m[x + 1][s] <= q1; default: ; endcase if (a[0]) m[y - 2] <= {b, a}; q0 <= m[y]; q1 <= {m[x], b}; end
  assign o = m[$signed(x)];
endmodule
