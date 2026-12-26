module t_dowh(input clk, input [7:0] a, output logic [7:0] o); always_comb begin int i; i = 0; o = 0; do begin o = o + (a >> i); i += 2; end while (i < 8); end endmodule
