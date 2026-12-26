// fn6 static fn name kept
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); if (x[0]) f = x; endfunction always_ff @(posedge clk) g <= f(a); logic [7:0] c = 0; always_ff @(posedge clk) if (a[0]) begin c = a; h <= a; end else h <= c; endmodule
