module m_1030(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [2:6];
  always @(posedge clk) begin if (!we) m[x + 1] <= q1; else m[x + 1][z[1:0]] <= m[x ^ y]; q0 <= m[y - 2]; q1 <= {m[{1'b0, x[2:0]}], b}; end
  assign o = m[3];
endmodule
