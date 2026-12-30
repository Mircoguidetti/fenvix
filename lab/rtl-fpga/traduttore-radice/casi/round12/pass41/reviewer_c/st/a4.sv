module a4(input clk, input [1:0] s, input [3:0][7:0] a, output logic [3:0][7:0] y);
logic [3:0][3:0][7:0] sh; for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 4; j++) assign sh[(i + j) % 4][j] = a[i]; assign y = sh[s]; endmodule
