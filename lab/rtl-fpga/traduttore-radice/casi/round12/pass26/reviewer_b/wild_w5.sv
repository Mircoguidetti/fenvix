module w5(input [3:0] i, input bit [2:0] n, output y, e);
 logic t; always_comb begin t = 1; unique if (!(i !=? n)) t = 0; end assign y = t;
 assign e = i != {1'b0, n};
endmodule
