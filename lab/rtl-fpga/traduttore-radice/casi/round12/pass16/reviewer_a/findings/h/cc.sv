module t_g1(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @* w = 7; always @(posedge clk) o <= w + a; endmodule
module t_g2(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always_comb w = 7; always @(posedge clk) o <= w + a; endmodule
module t_g3(input clk, input [7:0] a, output reg [7:0] o); localparam K = 3; reg [7:0] w; initial w = 5; always @* begin w = K; if (K > 2) w = K + 1; end always @(posedge clk) o <= w + a; endmodule
module t_g4(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; wire z = 0; always @* if (z) w = 1; else w = 2; always @(posedge clk) o <= w + a; endmodule
module t_g5(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(*) begin w[3:0] = 1; w[7:4] = a[3:0]; end always @(posedge clk) o <= w; endmodule
module t_g6(input clk, input [7:0] a, output reg [7:0] o, output reg [7:0] p); reg [7:0] w = 5; always @(*) begin w = 1; p = a; end always @(posedge clk) o <= w; endmodule
module t_g7(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(a) w = 1; always @(posedge clk) o <= w; endmodule
module t_g8(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(posedge clk) begin : bl int c = 0; c = c + 1; w <= c; end always @(posedge clk) o <= w; endmodule
module t_g9(input clk, input [7:0] a, output reg [7:0] o); function [7:0] f(input [7:0] x); reg [7:0] c; begin if (x[0]) c = x; f = c; end endfunction always @(posedge clk) o <= f(a); endmodule
module t_ga(input clk, input [7:0] a, output reg [7:0] o); task inc; output [7:0] r; integer n; begin n = n + 1; r = n; end endtask reg [7:0] t; always @(posedge clk) begin inc(t); o <= t; end endmodule
module t_gb(input clk, input [7:0] a, output reg [7:0] o); wire [7:0] v [3:0]; genvar i; generate for (i = 0; i < 4; i = i + 1) assign v[i] = a >> i; endgenerate integer k; always @(*) begin o = 0; for (k = 0; k < 4; k = k + 1) o = o + v[k]; end endmodule
module t_gc(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(a[0]) w = 1; always @(posedge clk) o <= w; endmodule
