module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule



















module z20(input clk, input [99:0] a, input [6:0] s, output logic [99:0] o); always_ff @(posedge clk) o <= $signed(a) >>> s ^ (a * 100'd12345) - o; endmodule
