module w1(input clk, input c, input [6:0] x, input [79:0] a, output reg [79:0] y0, output reg [79:0] y1, output reg [79:0] y2, output reg [79:0] y3, output reg [83:0] y4, output reg [3:0] y5, output reg [0:0] y6, output reg [7:0] y7, output reg [79:0] y8, output reg [0:0] y9, output reg [79:0] y10, output reg [79:0] y11, output reg [79:0] y12, output reg [15:0] y13, output reg [79:0] y14, output reg [39:0] y15, output reg [39:0] y16, output reg [39:0] y17, output reg [15:0] y18, output reg [3:0] y19, output reg [79:0] y20, output reg [0:0] y22, output reg [79:0] y23);
 reg [7:0] mem [0:127]; initial for (int i = 0; i < 128; i++) mem[i] = i * 3;
 function [6:0] f(input [6:0] x); integer k; begin for (k = 0; k < 7; k = k + 1) f[k] = ^(x >> k); end endfunction
 always @* y0 = {a[72:0], f(x)};
 always @(posedge clk) y1 <= {f(x), a[72:0]};
 always @* y2 = a >> f(x);
 always @(posedge clk) y3 <= a + f(x);
 always @* y4 = {12{f(x)}};
 always @(posedge clk) y5 <= a[f(x) +: 4];
 always @* y6 = a == f(x);
 always @(posedge clk) y7 <= mem[f(x)];
 always @* y8 = $signed(f(x));
 always @(posedge clk) y9 <= a < f(x);
 always @* y10 = f(x) * a;
 always @(posedge clk) y11 <= c ? f(x) : a;
 always @* y12 = {a[72:0], f(x)} ^ a;
 always @(posedge clk) y13 <= 16'(f(x));
 always @* y14 = a ^ {f(x), f(~x), f(x + 1)};
 always @(posedge clk) y15 <= {f(x), a[32:0]};
 always @* y16 = {a[32:0], f(x)};
 always @(posedge clk) y17 <= {33'd0, f(x)} + a[39:0];
 always @* y18 = {<<{f(x)}};
 always @(posedge clk) y19 <= $countones(f(x));
 always @* y20 = a[6:0] + f(x);
 always @* y22 = f(x) inside {[3:90]};
 always @(posedge clk) y23 <= f(x) << 3;
endmodule
