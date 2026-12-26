module p13(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 function [6:0] f(input [6:0] x, input m); integer k; begin
  if (m) for (k = 0; k < 7; k = k + 1) f[k] = x[6 - k]; else f = x;
 end endfunction
 function [6:0] g(input [6:0] x, input m); begin g = f(x, m); end endfunction
 always @(posedge clk) begin y <= g(a, m) == b; z <= g(b, m) + 16'd1; end
endmodule
