module top(input clk, input clk2, input [3:0] a, output logic [3:0] y);
 function automatic logic f(input logic [3:0] x); return ^x; endfunction
 logic [3:0] c; always_ff @(posedge clk2) c <= a;
 always_ff @(posedge clk iff f(c)) y <= y + a;
endmodule
