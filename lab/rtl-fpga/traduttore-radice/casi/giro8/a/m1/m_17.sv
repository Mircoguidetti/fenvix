module m_17(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [11:2];
  always @(posedge clk) begin case (s) 0: m[x] <= a; 1: m[y[2:0]] <= a + b; default: ; endcase q0 <= m[x ^ y]; if (we) q1 <= m[y]; end
  assign o = m[y[2:0]];
endmodule
