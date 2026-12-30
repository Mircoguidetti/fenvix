module g81 #(parameter R=4, C=3, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[3-i][ci%3] = t[3-i][(j+1)%3];
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if ((x[ri] & t[(i+1)%4][2].v) < x[3-i]) begin
     acc = t[3-i][(j+1)%3].f;
     if (en[i]) begin
      if (n[ri][(j+1)%3].v < (n[i][(j+1)%3].v & (t[0][j].v + x[ri]))) begin
       n[0][2].k = ((t[ri][ci%3].f ^ ((acc - n[3-i][ci%3].k) & x[ri])) | n[3-i][ci%3].v);
      end
     end
     else begin
      n[3-i][2-j] = '{v: x[i], f: t[3-i][ci%3].v, k: m[0]};
     end
    end
    else begin
     if (m[0]) continue;
     case (m)
      0: begin
       n[(i+1)%4][0] = t[3][(j+1)%3];
       if (t[3][2-j].k) break;
       case (t[(i+1)%4][ci%3].f)
        0: begin
         n[(i+1)%4][(j+1)%3].f = x[ri];
        end
        1: begin
         n[3-i][j].f = n[3-i][1].f;
         n[i][ci%3].f = acc;
        end
        default: ;
       endcase
      end
      1: begin
       n[i][(j+1)%3].v = x[2];
       if (m[0]) begin
        n[ri][0].f = t[3][ci%3].k;
        n[(i+1)%4] = n[(i+1)%4];
        n[i][j].v[4:1] = t[(i+1)%4][ci%3].v;
       end
      end
      default: ;
     endcase
     if (|acc) begin
      n[i][1].v = 2;
      n[ri][(j+1)%3] = '{v: x[i], f: n[(i+1)%4][j].f, k: j < (j+1)%3};
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
