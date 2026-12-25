module dd5(input clk, input [7:0] a, b, output logic [3:0] v, output logic [3:0] w); 
 always @(a[3:0] or b) v = a[3:0] + b; always @(a[3:0], a[7:4]) w = a[7:4] + a[3:0];
endmodule
