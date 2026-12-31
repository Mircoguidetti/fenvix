module t(input clk, input [3:0] a, input [2:0] n, input [7:0] d, input en, output logic [7:0] y, output logic [5:0] z);
 always_comb begin logic [3:0] k; k = 0; y = 0; z = 0; for (int i = 0; i < 8; i++) if (en | a[i%4]) begin y[i] = d[(i + int'(n)) % 8]; end end endmodule
