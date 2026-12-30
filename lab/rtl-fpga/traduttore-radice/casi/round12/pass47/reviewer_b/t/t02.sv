// reorder buffer: 64 structs, 4 allocate, 6 complete, 4 retire, flush from an index
module t02 #(parameter D = 64) (input logic clk, rst, input logic [3:0] av, input logic [3:0][37:0] ad, input logic [5:0] cv, input logic [5:0][5:0] ci, input logic [5:0][63:0] cd, input logic fl, input logic [5:0] fi, output logic [3:0] rv, output logic [3:0][63:0] rd, output logic [3:0][5:0] rdst, output logic [6:0] n);
  typedef struct packed {logic v, done, ex; logic [31:0] pc; logic [5:0] dst; logic [63:0] res;} e_t; e_t q [D]; logic [6:0] h, t;
  always_comb begin logic ok; ok = 1; for (int i = 0; i < 4; i++) begin automatic logic [5:0] x = h[5:0] + 6'(i); ok &= q[x].v & q[x].done; rv[i] = ok; rd[i] = q[x].res; rdst[i] = q[x].dst; end n = t - h; end
  always_ff @(posedge clk) begin logic [6:0] k; k = t;
    for (int i = 0; i < 4; i++) if (av[i] && 7'(k - h) < D) begin q[k[5:0]] <= '{v: 1, done: 0, ex: 0, pc: ad[i][31:0], dst: ad[i][37:32], res: '0}; k++; end
    for (int i = 0; i < 6; i++) if (cv[i]) begin q[ci[i]].done <= 1; q[ci[i]].res <= cd[i]; end
    for (int i = 0; i < 4; i++) if (rv[i]) q[6'(h + i)].v <= 0;
    h <= h + 7'($countones(rv)); t <= k;
    if (fl) begin for (int i = 0; i < D; i++) if (6'(i - h[5:0]) > 6'(fi - h[5:0])) q[i].v <= 0; t <= h + 7'(6'(fi - h[5:0])) + 1; end
    if (rst) begin foreach (q[i]) q[i] <= '0; h <= 0; t <= 0; end end
endmodule
