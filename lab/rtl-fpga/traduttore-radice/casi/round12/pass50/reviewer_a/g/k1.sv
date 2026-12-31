module t(input clk, input [3:0] i, input [1:0] j, output logic [7:0] a, b, c, output logic d, e);
 always_comb a = int'(i+j); assign b = int'(i+j); assign c = 8'(i+j); assign d = int'(i+j) == 16;
 always_comb begin e = 0; for (int k=16;k<20;k++) if (int'(i+j)==k) e = 1; end
endmodule
