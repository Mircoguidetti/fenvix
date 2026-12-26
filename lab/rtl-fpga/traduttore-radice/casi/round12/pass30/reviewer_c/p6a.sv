module p6a(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 task automatic f(input [6:0] x, input m, output [6:0] o [0:1]); integer k, j; begin
  for (j = 0; j < 2; j = j + 1) for (k = 0; k < 7; k = k + 1) o[j][k] = x[(k + j) % 7] ^ m;
 end endtask
 reg [6:0] t [0:1];
 always @* f(a, m, t);
 always @(posedge clk) begin y <= t[0] == b; z <= t[m] + 16'd1; end
endmodule
