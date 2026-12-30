module g91 #(parameter R=2, C=4, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == (i+1)%2) begin
     if ((t[i][ci].v - 12) >= t[(i+1)%2][(j+1)%4].k) begin
      if (m[0]) begin
       n[i][0].f = n[1][ci].v;
       n[ri][ci].f = x[ri];
       n[ri][(j+1)%4] = '{v: acc, f: acc, k: j < (j+1)%4};
      end
      if (en[0]) continue;
     end
     else begin
      if (en[ri]) continue;
      if (m[0]) begin
       n[0][(j+1)%4].k = x[0];
       n[1-i][j] = '{v: t[(i+1)%2][0].k, f: t[1][(j+1)%4].f, k: en[ri]};
       n[ri][j] = t[(i+1)%2][3-j];
      end
     end
    end
    else begin
     n[i][ci].f = t[i][ci].v;
    end
    case (ci)
     0: begin
      n[i][3-j].v = n[ri][ci].k;
      if (n[(i+1)%2][j].k) continue;
      acc = x[1-i];
     end
     default: ;
    endcase
    acc += x[ri];
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][(j+1)%4].v[3:0] = t[(i+1)%2][j].k;
    if (i == i) begin
     case (m)
      0: begin
       if (t[ri][j].k) continue;
       n[ri][ci].v[m] = (x[1] + acc);
       if (t[(i+1)%2][3-j].k) continue;
      end
      1: begin
       if (t[0][3].k) break;
       n[ri][ci] = t[ri][ci];
      end
      default: begin n[ri][3-j].v[2:2] = x[i]; end
     endcase
    end
    else begin
     case (t[(i+1)%2][ci].f)
      0: begin
       if (j < ci) break;
      end
      1: begin
       case (m)
        0: begin
         acc = x[0];
        end
        1: begin
         n[i][3] = t[ri][j];
         n[ri][ci] = n[ri][(j+1)%4];
         acc = 45;
        end
        default: ;
       endcase
       acc += t[1][ci].f;
       if (t[0][j].k) begin
        n[(i+1)%2][j].v[5:4] = t[ri][j].k;
       end
       else begin
        n[ri][ci].v = t[i][(j+1)%4].f;
       end
      end
      2: begin
       if (n[1][(j+1)%4].k) begin
        acc = (t[1][3-j].v + t[1-i][0].v);
       end
       else begin
        acc = t[1-i][0].f;
        n[ri][j].f = t[ri][j].k;
       end
      end
      default: ;
     endcase
     acc = x[ri];
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
