module t_c5(input clk, input [7:0] a, output logic [3:0] n); always_comb begin int i; i = 0; n = 0; do begin n += a[i]; i++; end while (i < 8); end endmodule
