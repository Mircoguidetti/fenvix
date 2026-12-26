// us4 same fn called from two places
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); if (x[0]) f = x; endfunction logic [7:0] y; always_ff @(posedge clk) begin y <= f(a); g <= f({a[6:0], a[7]}); end logic [7:0] m; always_ff @(posedge clk) begin if (a[0]) m = a; if (a[7]) m = {a[6:0], a[7]}; h <= m; end endmodule
