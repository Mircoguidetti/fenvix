module g38 #(parameter R=4, C=3, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[3-i][ci%3] = t[2][2];
    n[(i+1)%4][ci%3].v[m] = t[(i+1)%4][j].f;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[i][2-j].f)
     0: begin
      if (i == 3-i) begin
       n[ri][j].v = x[3-i];
       case (m)
        0: begin
         n[(i+1)%4] = t[(i+1)%4];
         n[i][0].v = (((33 ^ t[i][ci%3].k) - 26) & n[ri][ci%3].f);
         n[ri][2].k = t[0][1].k;
        end
        default: begin n[(i+1)%4][0].v[10:1] = x[ri]; end
       endcase
       if (t[(i+1)%4][2-j].k) continue;
      end
      if (t[0][j].k) continue;
     end
     default: begin n[(i+1)%4][2-j] = t[(i+1)%4][ci%3]; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
