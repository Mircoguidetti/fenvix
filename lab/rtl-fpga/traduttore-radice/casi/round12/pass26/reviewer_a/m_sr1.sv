module sr1(input s, r, output q, qn); nor (q, r, qn); nor (qn, s, q); endmodule
