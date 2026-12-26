// c1 const array in always w/ var index
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin static logic [7:0] T [4] = '{1, 3, 7, 15}; g = T[a[1:0]]; end assign h = (2 << a[1:0]) - 1; endmodule
