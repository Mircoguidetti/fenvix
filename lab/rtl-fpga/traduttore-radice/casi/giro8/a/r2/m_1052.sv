module m_1052(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [17:2];
  always @(posedge clk) begin if (we && b[1]) m[z][3:3] = a + b; m[x][6:5] = a; q0 <= m[y]; q1 <= {m[5], b}; end
  assign o = m[$signed(x)];
endmodule
