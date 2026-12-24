module m_1024(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [-2:-3];
  always @(posedge clk) begin if (!we) m[y[2:0]] = a; else m[{1'b0, x[2:0]}] = {b, a}; m[q0[3:0]] = a + b; if (x == y) m[x] = q1; q0 <= m[x ^ y]; q1 <= {m[{1'b0, x[2:0]}], b}; end
  assign o = m[$signed(x)];
endmodule
