module g12 #(parameter R=3, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) begin
     if (j < ci%3) begin
      if (en[2-i]) begin
       n[(i+1)%3][ci%3].k = (0 + ((0 + (n[2][ci%3].f & (x[i] - t[2][ci%3].v))) | x[ri%3]));
      end
      else begin
       n[2-i][2-j].k = n[(i+1)%3][2-j].f;
       n[(i+1)%3][0].v[m] = (n[ri%3][j].k | n[(i+1)%3][j].k);
       n[1][ci%3].k = acc;
      end
     end
     n[1][2].v = (t[(i+1)%3][(j+1)%3].k - t[(i+1)%3][ci%3].f);
    end
    else begin
     n[ri%3][j].f = (4 + t[1][2-j].k);
     acc += 5;
     acc += acc;
    end
    n[i][j].k = t[(i+1)%3][(j+1)%3].k;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci%3) continue;
    if (acc != t[ri%3][2-j].v) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
