module g95 #(parameter R=4, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) begin
     case (ci)
      0: begin
       n[3-i][ci].f = x[i];
       case (m)
        0: begin
         n[3-i][(j+1)%4].v[7:6] = n[i][ci].v;
         n[ri][ci].v[11:10] = (n[3][ci].k & n[(i+1)%4][j].k);
        end
        default: begin n[i][1].v[m] = 0; end
       endcase
      end
      1: begin
       if (en[(i+1)%4]) continue;
       if (j < ci) begin
        n[2][2] = t[i][ci];
        n[(i+1)%4][j].f = t[(i+1)%4][ci].v;
        n[ri][(j+1)%4].f = x[ri];
       end
       else begin
        n[i][ci].v[2:0] = t[ri][ci].f;
       end
      end
      2: begin
       case (ci)
        0: begin
         n[ri][3-j].v[14:0] = t[3][3-j].v;
        end
        1: begin
         n[ri][ci].v = t[(i+1)%4][ci].f;
        end
        default: ;
       endcase
       n[3][ci].k = x[i];
       n[(i+1)%4][(j+1)%4] = n[3-i][ci];
      end
      default: ;
     endcase
     n[i][3-j] = t[ri][j];
    end
    else begin
     n[(i+1)%4][ci].f = n[i][(j+1)%4].k;
     n[ri][(j+1)%4].v = (n[ri][j].v - ((t[3-i][ci].f | 52) + t[1][ci].v));
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
