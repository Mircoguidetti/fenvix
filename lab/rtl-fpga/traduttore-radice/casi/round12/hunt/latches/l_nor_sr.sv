module l_nor_sr(input clk, input s, r, output q, qn); assign q = ~(r | qn); assign qn = ~(s | q); endmodule
