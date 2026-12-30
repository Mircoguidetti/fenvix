module g158 #(parameter R=4, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i] = t[(i+1)%4];
    if (t[i][1-j].k) begin
     case (n[i][ci].f)
      0: begin
       n[ri][(j+1)%2].f = t[ri][1].f;
       case (t[(i+1)%4][ci].f)
        0: begin
         n[(i+1)%4][(j+1)%2].f = acc;
         n[ri][1].k = n[0][1-j].v;
         n[3][ci].k = n[ri][1-j].f;
        end
        default: ;
       endcase
       n[3-i][0].v = t[ri][ci].f;
      end
      default: begin n[ri][1-j].k = t[i][(j+1)%2].v; end
     endcase
     if (m[0]) begin
      n[3][ci].k = (t[ri][ci].f ^ n[i][j].v);
     end
     n[3-i][(j+1)%2].f = x[ri];
    end
    else begin
     n[(i+1)%4][(j+1)%2].k = acc;
     if (acc != x[ri]) continue;
    end
    n[ri][1-j].v[1:0] = ((acc | t[(i+1)%4][0].k) + (n[ri][(j+1)%2].v & n[(i+1)%4][1].f));
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (m[0]) begin
     n[1][1-j].f = t[(i+1)%4][j].f;
     case (t[i][ci].f)
      0: begin
       case (t[ri][j].f)
        0: begin
         n[3-i] = n[3];
        end
        1: begin
         n[ri] = t[ri];
         acc = n[(i+1)%4][(j+1)%2].f;
         n[ri][j].v[1:0] = acc;
        end
        2: begin
         n[(i+1)%4][0] = '{v: x[ri], f: acc, k: |acc};
         n[i][(j+1)%2].v[m] = acc;
         n[ri][ci].k = t[3][ci].v;
        end
        default: begin n[ri][0].k = 1; end
       endcase
      end
      1: begin
       if (|acc) continue;
       if (n[3-i][1-j].f != t[0][0].v) break;
       if (|acc) begin
        n[ri][(j+1)%2].v[1:0] = x[ri];
        n[(i+1)%4][1].k = (x[ri] | n[i][1-j].v);
        n[3-i][(j+1)%2].k = n[i][1-j].k;
       end
      end
      2: begin
       n[ri][j].v = t[1][j].v;
       if (j < ci) begin
        n[(i+1)%4][j].f = n[ri][ci].k;
        acc = t[ri][ci].v;
        n[3-i][j].f = acc;
       end
       else begin
        n[(i+1)%4][1-j] = t[3-i][1];
       end
       case (t[i][(j+1)%2].f)
        0: begin
         n[ri][j].k = n[ri][0].k;
         n[3-i][1-j].k = t[i][(j+1)%2].k;
        end
        default: ;
       endcase
      end
      default: ;
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
