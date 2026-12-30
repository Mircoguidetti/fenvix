module t22(input clk, input [3:0] a, b, output logic [4:0] y, output logic [7:0] m); // specparam-free mixes: signed const compare, integer overflow compare
 always_comb begin y = (a - b < 0) ? 5'd1 : (a - b) >> 1; m = (a + b) / 2 + {a} - 1; end endmodule
