module t(input [15:0] a, output logic [15:0] y);
always_comb begin y = 0; for (int j = 0, k = 15; j < k; j++, k--) begin y[j] = a[k]; y[k] = a[j]; end end
endmodule
