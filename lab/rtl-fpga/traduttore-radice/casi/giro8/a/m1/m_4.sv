module m_4(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [0:0] m [0:4];
  always @(posedge clk) begin if (s[1]) begin m[y - 2] = a; m[x[3:1]] = b; end if (x == y) begin m[x[3:1]] = b; m[$signed(x)] = m[q0[3:0]]; end m[x[3:1]] = a; q0 <= m[x]; q1 <= m[q0[3:0]] + a; end
  assign o = m[y[2:0]];
endmodule
