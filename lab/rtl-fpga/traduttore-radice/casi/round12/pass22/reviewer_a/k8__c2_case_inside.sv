// c2 case inside
module t(input signed [7:0] a, output logic [7:0] g, h); always_comb case (type(a)'(a + 1)) inside [1:9]: g = 1; default: g = 0; endcase assign h = a >= 0 && a < 9; endmodule
