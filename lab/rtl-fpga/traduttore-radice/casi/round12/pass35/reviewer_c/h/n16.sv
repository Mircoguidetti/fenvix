module t(input clk, input s, r, output q, qn); nor (q, r, qn); nor (qn, s, q); endmodule
