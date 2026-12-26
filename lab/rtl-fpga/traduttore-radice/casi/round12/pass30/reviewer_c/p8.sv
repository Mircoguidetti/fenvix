module p8(input clk, input [6:0] a, b, input [2:0] m, output reg y, output reg [15:0] z);
 function [6:0] f(input [6:0] x, input [2:0] m);
  begin f[m] = 1; f[6 - m] = x[0]; for (int i = 0; i < 7; i = i + 1) if (i != m && i != 6 - m) f[i] = x[i]; end
 endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 16'd1; end
endmodule
