module g29 #(parameter R=4, C=2, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == i) continue;
    n[3-i][0].f = (x[1] ^ t[ri][1-j].f);
    n[3][1-j] = '{v: acc, f: x[3], k: |acc};
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if ((t[ri][(j+1)%2].k | 13) != t[3-i][ci].k) break;
    n[3][0] = '{v: n[ri][j].v, f: t[i][(j+1)%2].k, k: en[3-i]};
    n[3-i][j].v = n[ri][(j+1)%2].k;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
