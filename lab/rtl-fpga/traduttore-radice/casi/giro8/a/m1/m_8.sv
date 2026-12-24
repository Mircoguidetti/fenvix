module m_8(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [2:9];
  always @(posedge clk) begin case (s) 0: m[{1'b0, x[2:0]}] <= a; 1: m[$signed(x)][7:3] <= ~a; default: ; endcase case (s) 0: m[$signed(x)][z[1:0]] <= ~a; 1: m[z][z[1:0]] <= a + b; default: ; endcase if (a[0]) m[x ^ y] <= a; end
  always @(posedge clk) begin q0 <= m[y[2:0]]; q1 <= m[q0[3:0]] + a; end
  assign o = m[6];
endmodule
