module m_32(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [3:0] m [1:0];
  always @(posedge clk) begin if (x == y) begin m[{1'b0, x[2:0]}] = q1; m[x + 1] = a + b; end case (s) 0: m[x + 1] = a; 1: m[y - 2] = b; default: ; endcase q0 <= m[z]; q1 <= {m[y], b}; end
  assign o = m[x ^ y];
endmodule
