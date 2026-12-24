module m_1004(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [7:0] m [11:2];
  always @(posedge clk) begin case (s) 0: m[{1'b0, x[2:0]}][z[1:0]] <= $signed(a[3:0]); 1: m[4][2:2] <= m[y - 2]; default: ; endcase if (a[0]) begin m[z] <= ~a; m[x + 1][z +: 2] <= a; end case (s) 0: m[z][s] <= m[x[3:1]]; 1: m[z][z[1:0]] <= b; default: ; endcase end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= {m[x[3:1]], b}; end
  assign o = m[x[3:1]];
endmodule
