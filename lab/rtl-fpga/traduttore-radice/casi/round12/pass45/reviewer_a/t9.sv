module t9 #(parameter N = 64)(input clk, rst_n, input signed [N-1:0][7:0] a, b, output logic signed [31:0] y);
 localparam L = $clog2(N); logic signed [N-1:0][31:0] t [L+1];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int l = 0; l <= L; l++) t[l] <= '0; else begin for (int i = 0; i < N; i++) t[0][i] <= 32'($signed(a[i])) * 32'($signed(b[i])); for (int l = 0; l < L; l++) for (int i = 0; i < (N >> (l+1)); i++) t[l+1][i] <= t[l][2*i] + t[l][2*i+1]; end
 assign y = t[L][0];
endmodule
