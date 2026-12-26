// fn5 static counter
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); reg [7:0] c = 0; begin c = c + x; f = c; end endfunction always_ff @(posedge clk) begin g <= f(a); end logic [7:0] c = 0; always_ff @(posedge clk) begin c = c + a; h <= c; end endmodule
