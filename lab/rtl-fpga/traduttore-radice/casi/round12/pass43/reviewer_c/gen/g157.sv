module g157 #(parameter R=4, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%4][j].v = t[3][2-j].k;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri]) begin
     case (t[3-i][2-j].f)
      0: begin
       if (|acc) break;
       if (|acc) break;
      end
      default: begin n[ri][j].k = t[(i+1)%4][ci%3].k; end
     endcase
     if (en[ri]) begin
      n[2][j] = '{v: t[ri][2-j].f, f: t[3][(j+1)%3].f, k: m[0]};
     end
     else begin
      if (t[0][2-j].f >= (x[3-i] | ((t[ri][j].v | x[ri]) & acc))) begin
       n[1][(j+1)%3] = t[ri][ci%3];
      end
      if (j < (j+1)%3) begin
       n[ri][ci%3].f = acc;
       acc += t[(i+1)%4][ci%3].k;
       n[3][2-j] = t[3-i][2-j];
      end
     end
     if (i == 3-i) begin
      if (t[ri][j].k) begin
       n[ri][2-j].f = t[2][ci%3].v;
       n[1][ci%3].v[5:4] = acc;
       n[3-i][2].k = x[i];
      end
      else begin
       n[(i+1)%4] = t[ri];
       n[0][1].v = 30;
      end
     end
    end
    if (x[ri] != x[ri]) begin
     case (m)
      0: begin
       n[3-i][(j+1)%3].f = (n[0][1].f - n[(i+1)%4][ci%3].f);
      end
      1: begin
       n[(i+1)%4] = n[3-i];
       case (ci)
        0: begin
         n[ri] = t[i];
         n[ri] = n[ri];
         n[ri][ci%3].f = acc;
        end
        default: begin acc += n[(i+1)%4][j].v; end
       endcase
      end
      default: ;
     endcase
     n[3-i][ci%3].v = ((t[3-i][2-j].f ^ t[ri][2-j].v) | n[(i+1)%4][ci%3].k);
     if (t[ri][2].k) begin
      n[i][ci%3].f = ((x[i] & t[ri][2-j].k) ^ acc);
      if (j < 2-j) begin
       n[(i+1)%4][ci%3].f = t[(i+1)%4][(j+1)%3].k;
       n[i][2-j].v[4:1] = n[3-i][2-j].k;
       acc += x[ri];
      end
      else begin
       n[3-i][j].v[2:2] = t[0][2-j].k;
       acc = t[3-i][2-j].f;
      end
      n[0] = n[ri];
     end
     else begin
      n[3-i][(j+1)%3].v[5:5] = 0;
      n[0][ci%3].f = 7;
      if (en[3-i]) continue;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
