// fn7 static local not init
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); reg [7:0] c; begin if (x[0]) c = x; f = c; end endfunction always_ff @(posedge clk) g <= f(a); logic [7:0] c = 0; always_ff @(posedge clk) if (a[0]) begin c = a; h <= a; end else h <= c; endmodule
