module rl1(input en, input f, input [1:0] j, input [3:0] d, output [63:0] o);
logic [3:0] t [0:1][0:3];
always_latch if (en) t[0][j][1:0] = d[1:0];
always_latch if (f) t[1][j][1:0] = d[3:2];
assign o = {t[0][0], t[0][1], t[0][2], t[0][3], t[1][0], t[1][1], t[1][2], t[1][3]};
endmodule
module rl2(input en, input f, input [1:0] j, input [3:0] d, output [63:0] o);
logic [3:0] t [0:1][0:3];
always_comb begin for (int i = 0; i < 4; i++) t[0][i] = 0; t[0][j][1:0] = d[1:0]; end
always_comb begin for (int i = 0; i < 4; i++) t[1][i] = 0; t[1][j][1:0] = d[3:2]; end
assign o = {t[0][0], t[0][1], t[0][2], t[0][3], t[1][0], t[1][1], t[1][2], t[1][3]};
endmodule
module rl3(input en, input f, input [1:0] j, input [3:0] d, output [63:0] o);
logic [3:0] t [0:1][0:3];
always_latch if (en) t[0][j] = d;
always_latch if (f) t[1][j] = d;
assign o = {t[0][0], t[0][1], t[0][2], t[0][3], t[1][0], t[1][1], t[1][2], t[1][3]};
endmodule
