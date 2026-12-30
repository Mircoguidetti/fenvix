module g108 #(parameter R=2, C=4, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[(i+1)%2][(j+1)%4].v < ((t[(i+1)%2][ci].f - (t[ri][(j+1)%4].f - acc)) | n[ri][0].v)) continue;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (m[0]) begin
     n[(i+1)%2][ci] = '{v: t[1][j].v, f: x[i], k: m[0]};
     if (en[1-i]) break;
     n[(i+1)%2][ci] = '{v: t[1-i][j].k, f: n[1][(j+1)%4].f, k: en[ri]};
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
