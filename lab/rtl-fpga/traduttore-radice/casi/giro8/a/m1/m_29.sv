module m_29(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [8:0] m [-3:12];
  always @(posedge clk) begin if (!we) begin m[y - 2] <= $signed(a[3:0]); m[$signed(x)][7:6] <= a; end case (s) 0: m[y[2:0]][8:6] <= b; 1: m[7][z[1:0]] <= q1; default: ; endcase if (we) m[z][z[1:0]] <= {b, a}; else m[x[3:1]] <= $signed(a[3:0]); q0 <= m[y]; q1 <= {m[11], b}; end
  assign o = m[x ^ y];
endmodule
