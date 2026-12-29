
module t(input clk, input [15:0] v, input [15:0][3:0] dst, input [15:0][31:0] d, output logic [15:0] ov, output logic [15:0][31:0] o); logic [15:0][3:0] p; always_ff @(posedge clk) for (int j=0;j<16;j++) begin ov[j] <= 0; for (int k=0;k<16;k++) begin automatic logic [3:0] i = 4'(k) + p[j]; if (v[i] && dst[i] == j) begin ov[j] <= 1; o[j] <= d[i]; p[j] <= i + 1; end end end endmodule
