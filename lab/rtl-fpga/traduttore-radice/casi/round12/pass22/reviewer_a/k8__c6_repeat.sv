// c6 repeat
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 0; repeat (type(a)'(3)) g += a; end assign h = a * 3; endmodule
