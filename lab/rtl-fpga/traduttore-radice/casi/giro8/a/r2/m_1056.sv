module m_1056(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [0:19];
  always @(posedge clk) begin if (a[0]) begin m[z][s] = {b, a}; m[y[2:0]][z[1:0]] = ~a; end case (s) 0: m[19] = m[z]; 1: m[y[2:0]] = a + b; default: ; endcase q0 <= m[$signed(x)]; q1 <= m[x ^ y] + a; end
  assign o = m[z];
endmodule
