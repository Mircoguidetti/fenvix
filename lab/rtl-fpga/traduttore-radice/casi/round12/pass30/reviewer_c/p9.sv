module p9(input clk, input [70:0] a, b, input m, output reg y, output reg [80:0] z);
 function [70:0] f(input [70:0] x, input m); integer k; begin
  if (m) f = x; else for (k = 0; k < 71; k = k + 1) f[k] = x[70 - k];
 end endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 81'd1; end
endmodule
