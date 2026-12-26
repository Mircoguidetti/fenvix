module rp #(parameter R = 0, C = 3, N = 2)(input clk, input [2:0] j, input [3:0] d, input e, output [N*C*4-1:0] o);
logic [N-1:0][C-1:0][3:0] t; logic [3:0] u [0:N-1][0:C-1];
always_ff @(posedge clk) if (e && j < C) t[R][j] <= d;
always_ff @(posedge clk) if (!e && j < C) t[(R+1)%N][j] <= ~d;
always_ff @(posedge clk) if (e && j < C) u[R][j] <= d;
always_ff @(posedge clk) if (!e && j < C) u[(R+1)%N][j] <= ~d;
wire [3:0] z = u[e][j < C ? j : 0]; assign o = t ^ {(N*C){z}};
endmodule
module g1(input clk, input [2:0] j, k, input [3:0] d, input e, output [23:0] a, output [31:0] b, output [47:0] c, output [59:0] f);
rp #(0,3,2) x(clk, j, d, e, a); rp #(1,4,2) y(clk, k, d, e, b); rp #(2,4,3) z(clk, j, d, e, c); rp #(1,5,3) w(clk, k, d, e, f);
endmodule
module g2(input clk, input ck, input [2:0] j, k, input [3:0] d, input e, output [59:0] o, output [3:0] q);
logic [3:0] u [0:2][0:4]; logic [2:0] jj;
always_ff @(posedge clk) jj <= j < 5 ? j : 0;
always_ff @(posedge clk) if (jj < 5) u[0][jj] <= d;
always_ff @(posedge ck) if (k < 5 && k > 1) u[1][k] <= d;
always_ff @(negedge ck) for (int i = 0; i < 5; i++) if (i != k) u[2][i] <= u[1][i] + u[0][i];
assign q = u[e][jj]; for (genvar i = 0; i < 15; i++) assign o[4*i +: 4] = u[i/5][i%5];
endmodule
module g3(input clk, input ck, input [1:0] i, j, input [3:0] d, input e, output [47:0] o);
logic [3:0] u [0:2][0:3];
always_ff @(posedge clk) if (i < 2) u[i][j] <= d;
always_ff @(posedge ck) u[2][j] <= d + 1;
for (genvar i = 0; i < 12; i++) assign o[4*i +: 4] = u[i/4][i%4];
endmodule
module g4(input clk, input ck, input [1:0] i, j, input [3:0] d, input e, output [47:0] o);
logic [3:0] u [0:2][0:3]; task automatic put(input logic [1:0] r, c, input logic [3:0] v); if (r != 3) u[r][c] <= v; endtask
always_ff @(posedge clk) begin if (i[1] == 0) put(i, j, d); if (e) put(0, ~j, ~d); end
always_ff @(posedge ck) put(2, j, d + 1);
for (genvar i = 0; i < 12; i++) assign o[4*i +: 4] = u[i/4][i%4];
endmodule
