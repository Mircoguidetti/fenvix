module g188 #(parameter R=4, C=2, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (n[ri][1].v >= n[2][ci].f) break;
    if (m[0]) begin
     n[ri][ci].f = t[ri][j].f;
     case (t[(i+1)%4][ci].f)
      0: begin
       case (ci)
        0: begin
         n[ri][j].v[m] = (n[ri][j].f + acc);
         acc += x[(i+1)%4];
         n[3][ci].v[1:0] = t[i][1-j].v;
        end
        1: begin
         n[i] = n[(i+1)%4];
         acc += (acc - 36);
        end
        default: begin n[3-i] = t[3-i]; end
       endcase
       case (ci)
        0: begin
         n[i][ci].k = t[i][1-j].f;
        end
        default: ;
       endcase
       n[ri][ci].v = t[(i+1)%4][1-j].f;
      end
      1: begin
       n[ri][1-j].v = t[(i+1)%4][ci].f;
       if (t[i][1-j].k) begin
        n[ri][ci].f = n[3-i][j].v;
        n[ri][1-j] = t[(i+1)%4][0];
        n[i][ci].f = x[ri];
       end
       else begin
        n[1][j].f = x[(i+1)%4];
       end
       case (t[ri][(j+1)%2].f)
        0: begin
         n[2][ci] = '{v: 13, f: (t[3][j].f - x[i]), k: |acc};
         n[(i+1)%4][1-j].k = t[ri][1-j].k;
        end
        1: begin
         n[ri][1] = '{v: n[1][ci].v, f: x[1], k: t[0][0].k};
        end
        default: ;
       endcase
      end
      2: begin
       if (en[(i+1)%4]) begin
        n[2][0] = n[i][(j+1)%2];
        n[ri][j].v[7:1] = x[1];
        n[(i+1)%4][ci] = '{v: n[i][1-j].k, f: t[ri][1-j].k, k: i == ri};
       end
       else begin
        acc = t[ri][j].k;
       end
       if (i == 3-i) begin
        acc = (x[(i+1)%4] - n[(i+1)%4][j].f);
        n[3-i][1-j].k = t[i][0].f;
       end
      end
      default: begin n[ri][1-j] = t[ri][j]; end
     endcase
     if (t[3-i][ci].k) begin
      if (t[(i+1)%4][0].k) begin
       n[3] = t[3-i];
      end
      n[3-i][1-j].f = acc;
     end
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (t[(i+1)%4][1].f)
     0: begin
      n[ri][ci] = n[0][1-j];
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
