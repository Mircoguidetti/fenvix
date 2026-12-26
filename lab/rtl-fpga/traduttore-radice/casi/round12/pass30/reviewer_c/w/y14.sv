module y14m(input clk, input c, input [6:0] x, input [79:0] a, output reg [79:0] y14);
 reg [7:0] mem [0:127]; initial for (int i = 0; i < 128; i++) mem[i] = i * 3;
 function [6:0] f(input [6:0] x); integer k; begin for (k = 0; k < 7; k = k + 1) f[k] = ^(x >> k); end endfunction
 always @* y14 = a ^ {f(x), f(~x), f(x + 1)};
endmodule
