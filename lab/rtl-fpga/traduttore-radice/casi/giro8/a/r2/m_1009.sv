module m_1009(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [0:0] m [0:9];
  always @(posedge clk) begin case (s) 0: m[q0[3:0]] <= m[x ^ y]; 1: m[y] <= b; default: ; endcase if (x == y) m[x] <= q1; case (s) 0: m[q0[3:0]] <= {b, a}; 1: m[5] <= $signed(a[3:0]); default: ; endcase end
  always @(posedge clk) begin q0 <= m[5]; if (we && b[1]) q1 <= m[x ^ y]; end
  assign o = m[$signed(x)];
endmodule
