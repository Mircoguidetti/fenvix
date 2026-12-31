// mesh of routers, instances with arrays of structures through ports
package np; typedef struct packed { logic [3:0] x, y; logic [23:0] d; } fl_t; typedef struct packed { logic v; fl_t f; } lk_t; endpackage
module rtr import np::*; #(parameter X=0, Y=0)(input logic clk, rst_n, input lk_t i [5], output logic [4:0] ir, output lk_t o [5], input logic [4:0] ord);
  fl_t q [5][4]; logic [4:0][1:0] h, t; logic [4:0][2:0] c; logic [4:0] ne; logic [4:0][2:0] dst; logic [4:0][4:0] rq, g; logic [4:0][2:0] rr;
  for (genvar p = 0; p < 5; p++) begin : in assign ne[p] = c[p] != 0, ir[p] = c[p] != 4; wire fl_t hd = q[p][h[p]]; assign dst[p] = hd.x > X ? 3'd1 : hd.x < X ? 3'd2 : hd.y > Y ? 3'd3 : hd.y < Y ? 3'd4 : 3'd0;
    for (genvar k = 0; k < 5; k++) assign rq[k][p] = ne[p] && dst[p] == k; wire pu = i[p].v & ir[p], po = |{g[0][p], g[1][p], g[2][p], g[3][p], g[4][p]};
    always_ff @(posedge clk) if (pu) q[p][t[p]] <= i[p].f;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h[p] <= 0; t[p] <= 0; c[p] <= 0; end else begin h[p] <= h[p] + 2'(po); t[p] <= t[p] + 2'(pu); c[p] <= c[p] + 3'(pu) - 3'(po); end end
  for (genvar k = 0; k < 5; k++) begin : ou always_comb begin g[k] = '0; o[k] = '0; for (int n = 4; n >= 0; n--) begin automatic logic [2:0] s = 3'((rr[k] + n) % 5); if (rq[k][s]) begin g[k] = '0; g[k][s] = ord[k]; o[k].v = 1; o[k].f = q[s][h[s]]; end end end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) rr[k] <= 0; else for (int n = 0; n < 5; n++) if (g[k][n]) rr[k] <= n == 4 ? 0 : n + 1; end
endmodule
module noc import np::*; #(parameter N=SIZE)(input logic clk, rst_n, input logic [N*N-1:0] iv, input logic [N*N-1:0][31:0] id, output logic [N*N-1:0] ir, ov, output logic [N*N-1:0][31:0] od, input logic [N*N-1:0] ore);
  lk_t li [N][N][5], lo [N][N][5]; logic [4:0] ri [N][N], ro [N][N];
  for (genvar x = 0; x < N; x++) for (genvar y = 0; y < N; y++) begin : n localparam I = x*N+y;
    rtr #(.X(x), .Y(y)) u(.clk, .rst_n, .i(li[x][y]), .ir(ri[x][y]), .o(lo[x][y]), .ord(ro[x][y]));
    assign li[x][y][0] = '{v: iv[I], f: id[I]}, ir[I] = ri[x][y][0], ov[I] = lo[x][y][0].v, od[I] = lo[x][y][0].f, ro[x][y][0] = ore[I];
    if (x < N-1) assign li[x][y][1] = lo[x+1][y][2], ro[x][y][1] = ri[x+1][y][2]; else assign li[x][y][1] = '0, ro[x][y][1] = 1'b1;
    if (x > 0) assign li[x][y][2] = lo[x-1][y][1], ro[x][y][2] = ri[x-1][y][1]; else assign li[x][y][2] = '0, ro[x][y][2] = 1'b1;
    if (y < N-1) assign li[x][y][3] = lo[x][y+1][4], ro[x][y][3] = ri[x][y+1][4]; else assign li[x][y][3] = '0, ro[x][y][3] = 1'b1;
    if (y > 0) assign li[x][y][4] = lo[x][y-1][3], ro[x][y][4] = ri[x][y-1][3]; else assign li[x][y][4] = '0, ro[x][y][4] = 1'b1; end
endmodule
