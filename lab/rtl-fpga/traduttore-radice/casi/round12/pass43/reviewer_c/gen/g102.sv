module g102 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci) begin
     if (m[0]) begin
      if (en[1]) continue;
      if (n[ri][ci].k) begin
       n[ri][ci].v[8:1] = t[ri][ci].v;
      end
      else begin
       n[1-i][j].k = t[ri][ci].f;
       n[ri][ci].k = t[0][ci].k;
       n[ri][ci].v[m] = t[1-i][ci].v;
      end
      if (i == 1) continue;
     end
     n[ri][(j+1)%4].k = t[ri][j].v;
     n[i][(j+1)%4].v = t[1][1].f;
    end
    else begin
     case (ci)
      0: begin
       if (en[i]) begin
        n[(i+1)%2][3-j] = t[(i+1)%2][ci];
       end
       else begin
        acc += t[i][ci].v;
       end
      end
      1: begin
       n[1][3-j] = t[0][ci];
      end
      2: begin
       case (m)
        0: begin
         n[0][3-j] = '{v: x[0], f: t[1-i][ci].v, k: m[0]};
        end
        1: begin
         acc = n[(i+1)%2][2].f;
        end
        default: ;
       endcase
      end
      default: ;
     endcase
     case (t[i][3-j].f)
      0: begin
       if (|acc) break;
      end
      default: begin n[(i+1)%2][j].v[12:2] = x[ri]; end
     endcase
    end
    case (ci)
     0: begin
      n[ri][3].v[m] = (n[1-i][ci].k ^ t[0][0].v);
      if ((t[1-i][3-j].k | x[ri]) == n[1-i][ci].f) begin
       n[0][3-j].v[7:0] = ((acc & acc) - (t[(i+1)%2][3-j].k ^ n[i][ci].f));
      end
      acc = t[1-i][ci].k;
     end
     1: begin
      acc = (acc - (acc ^ ((t[ri][j].k - x[ri]) | acc)));
     end
     2: begin
      acc = (t[0][3-j].v + acc);
      n[ri][j].k = (1 & t[(i+1)%2][ci].f);
     end
     default: begin n[1-i][(j+1)%4].k = t[1-i][ci].v; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
