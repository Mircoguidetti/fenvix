module g160 #(parameter R=2, C=4, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[1]) continue;
    n[(i+1)%2][0].f = (t[ri][j].f - acc);
    n[(i+1)%2][(j+1)%4].v[4:3] = n[ri][3-j].k;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     case (ci)
      0: begin
       n[ri][0].v[1:1] = n[(i+1)%2][ci].v;
       if (i == ri) continue;
      end
      1: begin
       case (m)
        0: begin
         n[(i+1)%2][3-j].k = t[1-i][3-j].k;
        end
        1: begin
         n[ri][1].f = (t[ri][ci].f & n[i][ci].f);
         n[ri][j].v = x[ri];
         n[(i+1)%2][ci] = '{v: t[(i+1)%2][1].f, f: (n[ri][2].f - acc), k: |acc};
        end
        2: begin
         n[(i+1)%2][j].f = acc;
        end
        default: ;
       endcase
      end
      2: begin
       n[ri][j].v = t[(i+1)%2][ci].k;
       if (j < 2) continue;
      end
      default: begin n[i][ci] = t[1-i][ci]; end
     endcase
    end
    else begin
     n[ri][ci].v[5:2] = x[(i+1)%2];
     n[1-i][ci].v = n[1-i][j].f;
    end
    n[ri][ci] = '{v: (t[0][1].f ^ 8), f: t[(i+1)%2][1].f, k: n[ri][(j+1)%4].f == 14};
    if (x[(i+1)%2] >= t[(i+1)%2][3-j].f) begin
     if (|acc) begin
      n[ri][2].v = t[(i+1)%2][ci].f;
      if ((x[ri] - 6) < acc) begin
       n[i][(j+1)%4].v[m] = n[ri][0].v;
      end
      n[ri][3-j].v = n[0][j].f;
     end
     n[ri][ci] = '{v: t[i][ci].v, f: 3, k: |acc};
    end
    else begin
     if (m[0]) continue;
     n[0][j].v = (4 & t[(i+1)%2][j].v);
     case (t[1-i][2].f)
      0: begin
       if (t[1][(j+1)%4].k) break;
       if (m[0]) begin
        n[(i+1)%2][ci] = '{v: (20 + (x[1-i] & t[(i+1)%2][1].v)), f: acc, k: j < 2};
        n[i][j].f = x[i];
       end
       else begin
        n[0][ci] = '{v: (t[i][ci].f & (48 - t[ri][3-j].k)), f: acc, k: |acc};
        acc += x[(i+1)%2];
       end
       if (x[ri] < n[ri][j].k) begin
        n[ri][(j+1)%4].v = x[(i+1)%2];
        n[ri][ci] = t[1][0];
        n[i][j].k = x[1-i];
       end
       else begin
        n[i][0].f = 7;
        n[ri][ci] = t[(i+1)%2][(j+1)%4];
       end
      end
      1: begin
       case (ci)
        0: begin
         n[(i+1)%2][j].k = ((n[ri][(j+1)%4].k & x[(i+1)%2]) | 0);
        end
        1: begin
         acc = 10;
         n[ri][ci].v[m] = (t[(i+1)%2][j].v | ((x[(i+1)%2] ^ 1) ^ t[ri][3-j].k));
         n[ri][3-j].k = acc;
        end
        default: ;
       endcase
       n[ri][j].k = t[ri][j].f;
       if (j < ci) begin
        acc += t[ri][ci].k;
        n[ri][j].v[3:3] = x[1-i];
       end
       else begin
        n[1-i][j].v = t[0][3-j].v;
        n[1-i][j] = '{v: t[i][(j+1)%4].f, f: (x[(i+1)%2] - (t[ri][3-j].f ^ t[ri][(j+1)%4].v)), k: |acc};
        n[ri][ci].v = 25;
       end
      end
      2: begin
       if (m[0]) begin
        n[0][3-j].k = t[(i+1)%2][3-j].f;
       end
      end
      default: begin n[i][ci] = n[ri][3-j]; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
