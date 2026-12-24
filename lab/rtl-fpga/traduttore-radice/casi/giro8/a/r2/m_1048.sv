module m_1048(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [32:0] m [2:9];
  always @(negedge clk) begin case (s) 0: m[x][31:21] <= m[x ^ y]; 1: m[x + 1] <= {b, a}; default: ; endcase if (a[0]) m[{1'b0, x[2:0]}] <= a; end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= {m[x], b}; end
  assign o = m[5];
endmodule
