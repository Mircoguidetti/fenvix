module gp1(input logic clk, input logic [3:0] we, input logic [3:0][2:0] ad, input logic [3:0][3:0] be, input logic [3:0][15:0] wd, input logic [2:0] ra, output logic [15:0] q);
 logic [15:0] m [8]; for (genvar p = 0; p < 4; p++) always_ff @(posedge clk) for (int b = 0; b < 4; b++) if (we[p] && be[p][b]) m[ad[p]][b*4 +: 4] <= wd[p][b*4 +: 4]; assign q = m[ra]; endmodule
module gp2(input logic clk, input logic [2:0] we, input logic [2:0][1:0] ad, input logic [2:0][3:0] wd, output logic [3:0][3:0] q);
 for (genvar p = 0; p < 3; p++) always @(posedge clk) if (we[p]) q[ad[p]] <= wd[p]; endmodule
module gp3(input logic clk, input logic [2:0] we, input logic [2:0][1:0] ad, input logic [2:0][3:0] wd, output logic [3:0][3:0] q);
 for (genvar p = 2; p >= 0; p--) always @(posedge clk) for (int k = 0; k < 4; k++) if (we[p] && ad[p] == k) q[k] <= wd[p]; endmodule
module gp4(input logic clk, input logic [2:0] we, input logic [2:0][1:0] ad, input logic [2:0][3:0] wd, output logic [3:0][3:0] q);
 for (genvar p = 0; p < 3; p++) always @(posedge clk) if (we[p]) q[ad[p]] = wd[p] ^ q[p]; endmodule
module gp5(input logic clk, input logic we, input logic [1:0] ad, input logic [3:0] wd, output logic [3:0][3:0] q);
 for (genvar p = 0; p < 2; p++) always @(posedge clk) if (we) q[ad] <= wd + p; endmodule
module port6 #(parameter K = 0)(input logic clk, input logic we, input logic [2:0] a, input logic [7:0] d); always_ff @(posedge clk) for (int b = 0; b < 8; b++) if (we && d[b]) gp6.m[a][b] <= d[7-b]; endmodule
module gp6(input logic clk, input logic [1:0] we, input logic [1:0][2:0] a, input logic [1:0][7:0] d, input logic [2:0] r, output logic [7:0] q);
 logic [7:0] m [8]; for (genvar p = 0; p < 2; p++) port6 u(clk, we[p], a[p], d[p]); assign q = m[r]; endmodule
