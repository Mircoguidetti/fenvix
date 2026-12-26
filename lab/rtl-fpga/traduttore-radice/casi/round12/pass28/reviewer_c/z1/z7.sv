module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule






module z7(input clk, input [7:0] a, output logic [15:0] o); always_comb begin automatic logic [7:0] t = a; do begin o[7:0] = t; t = t - 3; end while (t > 250); o[15:8] = t; end endmodule













