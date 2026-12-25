module t(input clk, input [31:0] a, output logic [31:0] y, output logic [7:0] z);
  always_comb begin int k; y = 0; k = 0;
    for (int i = 0; i < 4; i++) begin for (int j = 0; j < 4; j++) begin if (a[i*4+j]) y = y + 32'(k); k = k + i; if (j == 2) break; end k = k + 1; end end
  always_comb begin int m; z = 0; m = 0;
    for (int i = 0; i < 3; i++) begin m = i; while (m < 5) begin z = z + (a[m] ? 8'(m) : 8'd1); m = m + 2; end z = z ^ 8'(m); end end
endmodule
