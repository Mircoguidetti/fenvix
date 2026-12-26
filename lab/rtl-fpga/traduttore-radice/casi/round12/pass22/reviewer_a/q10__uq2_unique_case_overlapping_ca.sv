// uq2 unique case overlapping casez
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 0; unique casez (a[1:0]) 2'b?1: g = 1; 2'b1?: g = 2; default: g = 3; endcase end always_comb begin h = 0; if (a[0]) h = 1; else if (a[1]) h = 2; else h = 3; end endmodule
