module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule














module z15(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x, y; always @(posedge clk) begin x = a; y = x ^ o; if (y[0]) begin x = y; y = a; end o <= x + y; end endmodule





