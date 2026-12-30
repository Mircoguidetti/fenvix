module a2(input clk, rst_n, input [3:0] we, input [3:0][2:0] a, input [3:0][7:0] d, output logic [7:0][7:0] q);
for (genvar b = 0; b < 8; b++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q[b] <= 0; else begin for (int p = 0; p < 4; p++) if (we[p] && a[p] == b) q[b] <= d[p]; end endmodule
