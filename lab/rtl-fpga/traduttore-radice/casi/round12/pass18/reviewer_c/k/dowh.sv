module t(input clk, input [7:0] a, output logic [7:0] o); always_comb begin int i; i = 0; o = a; do begin o = o + i; i++; end while (i < 5); end endmodule
