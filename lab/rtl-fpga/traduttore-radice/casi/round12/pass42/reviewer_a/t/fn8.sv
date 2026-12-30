module t(input clk, en, input [7:0][7:0] a, output logic [7:0] y); typedef struct packed {logic [7:0] h; logic v;} e_t; e_t [7:0][7:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) if (en) q[i][j].h <= j == 0 ? a[i] : q[i][j == 0 ? 0 : j-1].h;
 assign y = q[1][7].h; endmodule
