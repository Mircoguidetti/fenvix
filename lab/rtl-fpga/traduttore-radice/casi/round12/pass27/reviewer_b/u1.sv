// index arithmetic on multi-dim arrays: Runner.reach
module u1(input clk, input [1:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
logic [3:0] t [0:2][0:3][0:1];
always_latch if (we[0]) if (i < 2) t[i][j][k[0]] = d;
always_latch if (we[1]) t[2][j][k[1]] = ~d;
for (genvar a = 0; a < 3; a++) for (genvar b = 0; b < 4; b++) for (genvar c = 0; c < 2; c++) assign o[(a*8+b*2+c)*4 +: 4] = t[a][b][c];
endmodule
module u2(input clk, input [1:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
logic [3:0] t [0:2][0:3][0:1];
always_latch if (we[0]) if (i != 2) t[i][j][k[0]] = d;
always_latch if (we[1]) if (k > 3) t[k[1:0]][j][k[1]] = ~d;
for (genvar a = 0; a < 3; a++) for (genvar b = 0; b < 4; b++) for (genvar c = 0; c < 2; c++) assign o[(a*8+b*2+c)*4 +: 4] = t[a][b][c];
endmodule
module u3(input clk, input [1:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
logic [3:0] t [3:1][-1:2][5:4];
always_latch if (we[0]) if (i > 1) t[i][32'(j) - 1][4 + k[0]] = d;
always_latch if (we[1]) t[1][32'(j) - 1][5 - k[1]] = ~d;
for (genvar a = 0; a < 3; a++) for (genvar b = 0; b < 4; b++) for (genvar c = 0; c < 2; c++) assign o[(a*8+b*2+c)*4 +: 4] = t[a+1][b-1][c+4];
endmodule
module u4(input clk, input [1:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
logic [3:0] t [0:2][0:3][0:1];
always_comb begin foreach (t[, b, c]) begin t[0][b][c] = b; t[1][b][c] = c; end if (i < 2) t[i][j][k[0]] = d; end
always_comb begin foreach (t[, b, c]) t[2][b][c] = 5; if (we[1]) t[2][j][k[1]] = ~d; end
for (genvar a = 0; a < 3; a++) for (genvar b = 0; b < 4; b++) for (genvar c = 0; c < 2; c++) assign o[(a*8+b*2+c)*4 +: 4] = t[a][b][c];
endmodule
module u5(input clk, input [2:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
logic [2:0][3:0][1:0][3:0] t;
always_latch if (we[0]) if (i < 2) t[i][j][k[0]] = d;
always_latch if (we[1]) t[2][j][k[1]] = ~d;
assign o = t;
endmodule
module u6(input clk, input [2:0] i, input [1:0] j, input [2:0] k, input [3:0] d, input [1:0] we, output [95:0] o);
typedef struct packed {logic [2:0][3:0] x; logic [3:0][2:0] y; logic [7:0] z;} s_t; s_t s [0:2]; 
always_latch if (we[0]) if (i < 3) s[0].x[i] = d;
always_latch if (we[1]) s[0].y[j] = d[2:0];
always_ff @(posedge clk) begin if (i < 3) s[1].x[i] <= d; s[1].z[k -: 2] <= d[1:0]; s[2] <= s[1]; s[2].y[j][1] <= d[0]; end
assign o = {s[0], s[1], s[2]};
endmodule
