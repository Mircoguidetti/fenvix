module t09 #(parameter L = 64, D = 64) (input logic clk, rst_n, en, input logic [L-1:0][7:0] d, input logic [$clog2(D)-1:0] tap, output logic [L-1:0][7:0] q, sk); // skew triangles in one block: lane i is late by i
  logic [7:0] p [L][D]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < L; i++) for (int j = 0; j < D; j++) p[i][j] <= '0; else if (en) for (int i = 0; i < L; i++) begin p[i][0] <= d[i]; for (int j = 1; j < D; j++) if (j <= i) p[i][j] <= p[i][j-1]; end
  always_comb for (int i = 0; i < L; i++) begin sk[i] = p[i][i]; q[i] = p[i][tap]; end endmodule
