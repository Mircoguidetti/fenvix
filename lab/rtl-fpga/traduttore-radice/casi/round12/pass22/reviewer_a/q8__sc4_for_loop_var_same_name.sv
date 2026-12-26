// sc4 for loop var same name
module t(input [7:0] a, output logic [7:0] g, h); int i; always_comb begin i = 3; g = 0; for (int i = i; i < 8; i++) g += a[i]; end assign h = 0; endmodule
