// mesh of 6 x 6 routers with 5 ports each, instances in a generate, xy routing, one flit buffers, links in packed arrays
module t13k4_r #(parameter X = 0, Y = 0) (input logic clk, rst, input logic [4:0][35:0] fi, input logic [4:0] vi, output logic [4:0] ro, output logic [4:0][35:0] fo, output logic [4:0] vo, input logic [4:0] ri);
  logic [35:0] b [5][2]; logic [1:0] n [5]; logic rp [5], wp [5]; logic [2:0] rt [5], ptr [5]; logic [4:0][4:0] rq, gr;
  always_comb for (int i = 0; i < 5; i++) begin automatic logic [35:0] h = b[i][rp[i]]; rt[i] = h[2:0] > X ? 3'd1 : h[2:0] < X ? 3'd2 : h[5:3] > Y ? 3'd3 : h[5:3] < Y ? 3'd4 : 3'd0; for (int o = 0; o < 5; o++) rq[o][i] = n[i] != 0 && rt[i] == o; ro[i] = n[i] != 2; end
  always_comb begin gr = '0; for (int o = 0; o < 5; o++) begin fo[o] = '0; vo[o] = |rq[o]; for (int k = 0; k < 5; k++) begin automatic int i = (ptr[o] + k) % 5; if (rq[o][i] && gr[o] == 0) begin gr[o][i] = 1; fo[o] = b[i][rp[i]]; end end end end
  always_ff @(posedge clk) if (rst) for (int i = 0; i < 5; i++) begin n[i] <= 0; rp[i] <= 0; wp[i] <= 0; ptr[i] <= 0; end else for (int i = 0; i < 5; i++) begin logic po; po = 0; for (int o = 0; o < 5; o++) po |= gr[o][i] & ri[o]; if (vi[i] && ro[i]) begin b[i][wp[i]] <= fi[i]; wp[i] <= ~wp[i]; end if (po) rp[i] <= ~rp[i]; n[i] <= n[i] + (vi[i] & ro[i]) - po; if (vo[i] & ri[i]) for (int k = 0; k < 5; k++) if (gr[i][k]) ptr[i] <= k == 4 ? 0 : k + 1; end
endmodule
module t13k4 #(parameter K = 4) (input logic clk, rst, input logic [K-1:0][K-1:0][35:0] fi, input logic [K-1:0][K-1:0] vi, output logic [K-1:0][K-1:0] ro, output logic [K-1:0][K-1:0][35:0] fo, output logic [K-1:0][K-1:0] vo);
  logic [4:0][35:0] f [K][K], g [K][K]; logic [4:0] a [K][K], b [K][K], c [K][K], d [K][K];
  for (genvar y = 0; y < K; y++) for (genvar x = 0; x < K; x++) begin : r t13k4_r #(x, y) u(.clk, .rst, .fi(f[y][x]), .vi(a[y][x]), .ro(b[y][x]), .fo(g[y][x]), .vo(c[y][x]), .ri(d[y][x]));
    assign f[y][x][0] = fi[y][x], a[y][x][0] = vi[y][x], ro[y][x] = b[y][x][0], fo[y][x] = g[y][x][0], vo[y][x] = c[y][x][0], d[y][x][0] = 1;
    if (x > 0) assign f[y][x][2] = g[y][x-1][1], a[y][x][2] = c[y][x-1][1], d[y][x][2] = b[y][x-1][1]; else assign f[y][x][2] = 0, a[y][x][2] = 0, d[y][x][2] = 1;
    if (x < K-1) assign f[y][x][1] = g[y][x+1][2], a[y][x][1] = c[y][x+1][2], d[y][x][1] = b[y][x+1][2]; else assign f[y][x][1] = 0, a[y][x][1] = 0, d[y][x][1] = 1;
    if (y > 0) assign f[y][x][4] = g[y-1][x][3], a[y][x][4] = c[y-1][x][3], d[y][x][4] = b[y-1][x][3]; else assign f[y][x][4] = 0, a[y][x][4] = 0, d[y][x][4] = 1;
    if (y < K-1) assign f[y][x][3] = g[y+1][x][4], a[y][x][3] = c[y+1][x][4], d[y][x][3] = b[y+1][x][4]; else assign f[y][x][3] = 0, a[y][x][3] = 0, d[y][x][3] = 1; end
endmodule
