module m_1038(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [1:0];
  always @(posedge clk) begin if (!we) m[q0[3:0]][z[1:0]] <= a; q0 <= m[y]; q1 <= {m[z], b}; end
  assign o = m[$signed(x)];
endmodule
