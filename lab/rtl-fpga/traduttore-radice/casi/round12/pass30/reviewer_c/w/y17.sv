module y17m(input clk, input c, input [6:0] x, input [79:0] a, output reg [39:0] y17);
 reg [7:0] mem [0:127]; initial for (int i = 0; i < 128; i++) mem[i] = i * 3;
 function [6:0] f(input [6:0] x); integer k; begin for (k = 0; k < 7; k = k + 1) f[k] = ^(x >> k); end endfunction
 always @(posedge clk) y17 <= {33'd0, f(x)} + a[39:0];
endmodule
