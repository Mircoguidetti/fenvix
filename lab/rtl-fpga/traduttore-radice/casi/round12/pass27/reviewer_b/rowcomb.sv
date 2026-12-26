module rc1(input [2:0] j, input [3:0] d, input e, output [23:0] o);
logic [1:0][2:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '0; if (j < 3) t[i][j] = d ^ {4{e}} ^ 4'(i); end
assign o = t;
endmodule
module rc2(input [1:0] j, input [3:0] d, input e, output [23:0] o);
logic [1:0][2:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '0; if (j < 3) t[i][j] = d ^ {4{e}} ^ 4'(i); end
assign o = t;
endmodule
module rc3(input [7:0] j, input [3:0] d, input e, output [39:0] o);
logic [1:0][4:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '0; if (j < 5) t[i][j] = d ^ {4{e}} ^ 4'(i); end
assign o = t;
endmodule
module rc4(input clk, input [2:0] j, input [3:0] d, input e, output [23:0] o);
logic [1:0][2:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_ff @(posedge clk) if (e && j < 3) t[i][j[1:0]] <= d ^ 4'(i);
assign o = t;
endmodule
module rc5(input [2:0] j, input [3:0] d, input e, output [23:0] o);
logic [1:0][2:0][3:0] t;
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '0; for (int k = 0; k < 3; k++) if (j == k) t[i][k] = d ^ {4{e}} ^ 4'(i); end
assign o = t;
endmodule
module rl4(input [1:0] j, input [3:0] d, output [63:0] o);
logic [7:0] t [2][4];
for (genvar i = 0; i < 2; i++) always_comb begin t[i] = '{default: '0}; t[i][j][3:0] = d ^ 4'(i); end
assign o = {t[0][0], t[0][1], t[0][2], t[0][3], t[1][0], t[1][1], t[1][2], t[1][3]};
endmodule
