module g3 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri] = t[ri];
    if (en[ri]) break;
    case (m)
     0: begin
      if (i == 1) begin
       case (m)
        0: begin
         n[1][ci] = t[ri][3-j];
        end
        1: begin
         n[ri][ci].f = ((x[ri] - n[ri][j].v) & (n[1][j].v + 0));
         n[ri][j].v[m] = n[(i+1)%2][3-j].v;
         n[1-i][3-j].v = (t[ri][ci].f - t[1-i][3-j].k);
        end
        default: begin n[0][j].v[7:2] = t[1-i][ci].k; end
       endcase
       case (ci)
        0: begin
         n[1-i][3-j].v[m] = acc;
         n[i][ci].k = acc;
        end
        1: begin
         n[(i+1)%2][(j+1)%4] = t[ri][j];
         acc += n[1-i][j].k;
        end
        2: begin
         n[1-i][ci].v = (t[ri][2].v & 37);
        end
        default: ;
       endcase
       acc = (((t[i][(j+1)%4].k & 54) + x[i]) ^ n[i][ci].v);
      end
      n[1][ci].f = t[i][ci].v;
     end
     1: begin
      if (i == ri) begin
       n[ri][ci].v[15:13] = t[1][3].k;
      end
      else begin
       if (m[0]) begin
        n[(i+1)%2][3-j].f = (x[i] | 6);
        n[ri][0] = '{v: n[ri][ci].f, f: (t[i][ci].v | ((x[i] - x[i]) - acc)), k: j < ci};
        n[(i+1)%2][ci].v[m] = t[1-i][ci].k;
       end
       else begin
        acc += ((t[(i+1)%2][(j+1)%4].k ^ t[ri][(j+1)%4].k) & acc);
        n[ri][ci].v[12:6] = x[(i+1)%2];
       end
      end
     end
     default: ;
    endcase
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[0][0].f)
     0: begin
      if (en[(i+1)%2]) break;
      n[(i+1)%2][ci].k = 0;
     end
     default: ;
    endcase
    n[i][2].k = acc;
    n[1][3].v = t[1][ci].k;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
