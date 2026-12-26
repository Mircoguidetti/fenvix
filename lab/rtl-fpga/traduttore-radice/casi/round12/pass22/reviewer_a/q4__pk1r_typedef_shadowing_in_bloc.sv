// pk1r typedef shadowing in block
module t(input [7:0] a, output logic [7:0] g, h); typedef logic [3:0] w_t; always_comb begin typedef logic [5:0] w_t; w_t x; x = a; g = x; end assign h = a[5:0]; endmodule
