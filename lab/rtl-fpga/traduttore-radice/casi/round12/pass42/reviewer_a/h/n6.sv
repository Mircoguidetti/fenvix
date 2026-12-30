module s1(input clk, en, input [15:0][7:0] a, input [3:0] r, output logic [7:0] y); logic [15:0][15:0][7:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) if (en) q[i][j] <= j == 0 ? a[i] : q[i][j == 0 ? 0 : j-1]; assign y = q[r][15]; endmodule
module s2(input clk, en, input [15:0][7:0] a, input [3:0] r, output logic [7:0] y); logic [15:0][15:0][7:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) if (en) q[i][j] <= j == 0 ? a[i] : q[i][j-1]; assign y = q[r][15]; endmodule
module s3(input clk, en, input [15:0][7:0] a, input [3:0] r, output logic [7:0] y); logic [15:0][15:0][7:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) if (en) begin if (j == 0) q[i][j] <= a[i]; else q[i][j] <= q[i][j-1]; end assign y = q[r][15]; endmodule
module s4(input clk, en, input [7:0][7:0] a, input [2:0] r, output logic [7:0] y); logic [7:0][7:0][7:0] q;
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) if (en) q[i][j] <= j == 0 ? a[i] : q[i][j == 0 ? 0 : j-1]; assign y = q[r][7]; endmodule
module s5(input clk, en, input [15:0][7:0] a, input [3:0] r, output logic [7:0] y); logic [15:0][7:0] q;
 always_ff @(posedge clk) for (int j = 0; j < 16; j++) if (en) q[j] <= j == 0 ? a[0] : q[j-1]; assign y = q[r]; endmodule
module s6(input clk, en, input [127:0][7:0] a, input [6:0] r, output logic [7:0] y); logic [127:0][7:0] q;
 always_ff @(posedge clk) for (int j = 0; j < 128; j++) if (en) q[j] <= j == 0 ? a[0] : q[j-1]; assign y = q[r]; endmodule
