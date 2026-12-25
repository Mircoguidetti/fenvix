module h2(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] k; always_ff @(posedge clk) k <= a[7:0];
 function [7:0] f(input [7:0] x); f = x + k; endfunction
 always @* o = f(d);
endmodule
