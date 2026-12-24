module m_3(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [9:0];
  always @(posedge clk) begin if (!we) m[$signed(x)] <= b; if (we && b[1]) begin m[z][4:0] <= $signed(a[3:0]); m[x ^ y] <= a + b; end if (x == y) m[x ^ y] <= m[$signed(x)]; end
  always @(posedge clk) begin q0 <= m[y]; q1 <= {m[y], b}; end
  assign o = m[$signed(x)];
endmodule
