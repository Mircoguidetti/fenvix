module m_11(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [4:-3];
  always @(negedge clk) begin m[y] <= a + b; m[x] <= a + b; case (s) 0: m[q0[3:0]] <= a; 1: m[x[3:1]] <= q1; default: ; endcase end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= m[0] + a; end
  assign o = m[$signed(x)];
endmodule
