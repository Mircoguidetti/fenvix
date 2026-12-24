module m_1007(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [2:0];
  always @(posedge clk) begin if (s[1]) begin m[$signed(x)] = a + b; m[q0[3:0]] = a; end if (we && b[1]) m[{1'b0, x[2:0]}] = a; else m[x ^ y] = q1; q0 <= m[y]; if (we && b[1]) q1 <= m[$signed(x)]; end
  assign o = m[x];
endmodule
