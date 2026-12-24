module m_1019(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [0:4];
  always @(posedge clk) begin if (!we) m[x][s] <= m[3]; if (we && b[1]) m[$signed(x)] <= a; else m[$signed(x)][s] <= q1; case (s) 0: m[z] <= ~a; 1: m[x[3:1]] <= a; default: ; endcase q0 <= m[x[3:1]]; q1 <= {m[x], b}; end
  assign o = m[$signed(x)];
endmodule
