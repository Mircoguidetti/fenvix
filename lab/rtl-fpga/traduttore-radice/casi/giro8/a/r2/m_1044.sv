module m_1044(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [2:0];
  always @(posedge clk) begin if (s[1]) begin m[$signed(x)] <= ~a; m[x[3:1]] <= a; end if (!we) begin m[z] <= b; m[z] <= {b, a}; end if (we && b[1]) m[q0[3:0]] <= {b, a}; else m[x[3:1]][0:0] <= $signed(a[3:0]); q0 <= m[y[2:0]]; if (we && b[1]) q1 <= m[z]; end
  assign o = m[y];
endmodule
