
module t53(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; typedef enum logic [1:0] {I, R, D} st; st p, x; always_ff @(posedge clk) if (rst) p <= I; else p <= x; always_comb begin x = p; unique case (p) I: if (c) x = R; R: if (n[0]) x = D; D: x = I; default: x = st'('x); endcase end logic [1:0] k; always_ff @(posedge clk) if (rst) k <= 0; else if (k == 0 && c) k <= 1; else if (k == 1 && n[0]) k <= 2; else if (k == 2) k <= 0; assign y = p; assign e = k;
endmodule
