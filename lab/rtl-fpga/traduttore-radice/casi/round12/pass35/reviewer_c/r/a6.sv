module sub(input [3:0] i, output logic [3:0] o); always_comb begin o = i; o[0] = o[3]; end endmodule
module t(input clk, input [3:0] a, output [3:0] y); wire [3:0] c [0:4]; assign c[0] = a; for (genvar g=0; g<4; g++) sub s(c[g], c[g+1]); assign y = c[4]; endmodule
