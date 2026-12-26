module fh #(parameter int N = 4)(input clk, input [N-1:0][7:0] a, b, input [N*8-1:0] f, output logic [N-1:0][7:0] y, output logic [N*8-1:0] z, output logic [7:0] w);
logic [N-1:0][7:0] q [2];
always_comb for (int n = 0; n < N; n++) y[n] = a[n] ^ b[N-1-n];
always_comb for (int n = 0; n < N; n++) z[8*n +: 8] = f[8*(N-1-n) +: 8];
always_ff @(posedge clk) for (int n = 0; n < N; n++) begin q[0][n] <= a[n]; q[1][n] <= q[0][n]; end
always_comb begin w = 0; for (int n = 1; n < N; n++) w |= q[1][n] & q[1][n-1]; end
endmodule
