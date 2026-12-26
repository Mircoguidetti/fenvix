// uq6 unique case inside
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 0; unique case (a) inside [0:100]: g = 1; [50:150]: g = 2; default: g = 3; endcase end assign h = a <= 100 ? 1 : a <= 150 ? 2 : 3; endmodule
