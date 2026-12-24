module m_18(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [0:0] m [2:0];
  always @(posedge clk) begin case (s) 0: m[y - 2] <= ~a; 1: m[x + 1] <= q1; default: ; endcase if (we) m[x + 1] <= $signed(a[3:0]); else m[$signed(x)] <= {b, a}; q0 <= m[{1'b0, x[2:0]}]; if (we) q1 <= m[y]; end
  assign o = m[x[3:1]];
endmodule
