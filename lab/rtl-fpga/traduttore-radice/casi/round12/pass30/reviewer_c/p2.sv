module p2(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 function [6:0] f(input [6:0] x, input m); integer k; begin
  if (m) f = x;
  else for (k = 0; k < 7; k = k + 1) f[k] = x[6 - k];
 end endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 16'd1; end
endmodule
