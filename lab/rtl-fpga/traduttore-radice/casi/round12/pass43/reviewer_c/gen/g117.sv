module g117 #(parameter R=2, C=2, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[1-i][ci].v[1:0] = (t[ri][1].v + t[ri][0].f);
    case (m)
     0: begin
      if (n[1-i][1].k) begin
       n[(i+1)%2][1-j].v = n[1-i][1-j].k;
       if (t[ri][j].k) begin
        n[ri][j].v = (t[i][ci].k & (n[ri][(j+1)%2].k | t[1][j].k));
        n[(i+1)%2][ci].v[2:2] = t[i][ci].v;
       end
       if (i == i) begin
        n[1][ci] = n[(i+1)%2][ci];
        n[i][ci].v[m] = t[ri][(j+1)%2].f;
       end
       else begin
        n[ri][1-j] = '{v: x[ri], f: t[1-i][ci].k, k: m[0]};
        n[i][1].k = n[1][1-j].f;
       end
      end
      else begin
       if (|acc) begin
        n[ri][ci].f = t[0][ci].v;
        n[ri][1-j] = n[0][j];
        n[(i+1)%2][1-j].k = n[0][j].k;
       end
       else begin
        n[1][j].v[m] = t[ri][(j+1)%2].v;
        n[ri][j].k = t[ri][1].f;
       end
       if ((t[ri][ci].f ^ x[(i+1)%2]) == t[i][0].k) continue;
       n[i][(j+1)%2] = n[ri][(j+1)%2];
      end
     end
     1: begin
      n[(i+1)%2][ci] = '{v: 21, f: 6, k: en[ri]};
     end
     2: begin
      case (n[ri][1-j].f)
       0: begin
        acc += t[i][j].f;
        if (t[i][ci].k) begin
         n[ri][ci] = n[ri][(j+1)%2];
         n[1][ci].v = (49 + (t[ri][(j+1)%2].k ^ t[ri][ci].k));
        end
        else begin
         n[0][j].v[m] = n[0][0].v;
        end
       end
       1: begin
        if (en[1]) break;
        n[0][ci].v = t[ri][j].f;
       end
       default: ;
      endcase
      case (ci)
       0: begin
        if ((7 | 2) >= x[ri]) begin
         n[ri][j] = n[1-i][(j+1)%2];
         n[1-i][(j+1)%2] = '{v: x[ri], f: (acc + n[i][j].f), k: t[0][(j+1)%2].k};
         acc += acc;
        end
       end
       1: begin
        n[0][(j+1)%2].v = (6 & acc);
        n[ri][1-j].v[3:1] = t[ri][j].f;
        if (j < j) begin
         n[1-i][0] = t[ri][(j+1)%2];
        end
        else begin
         n[0][j].f = 0;
        end
       end
       2: begin
        if (m[0]) begin
         n[i][1] = '{v: t[ri][1-j].v, f: x[ri], k: m[0]};
         n[ri][(j+1)%2].f = (t[0][(j+1)%2].f | 3);
         n[0][1-j].f = 0;
        end
        n[1-i] = t[1-i];
       end
       default: ;
      endcase
      case (t[(i+1)%2][(j+1)%2].f)
       0: begin
        if (t[i][(j+1)%2].k < 15) continue;
       end
       1: begin
        case (ci)
         0: begin
          n[i][(j+1)%2].f = (x[i] - t[i][ci].k);
          n[ri][1-j].v = 13;
          n[ri][(j+1)%2] = '{v: t[ri][(j+1)%2].f, f: (t[ri][(j+1)%2].v & ((t[ri][ci].v - (t[(i+1)%2][ci].k | x[(i+1)%2])) + x[ri])), k: t[(i+1)%2][1].f < t[1-i][(j+1)%2].f};
         end
         1: begin
          n[0][0].v[m] = (x[(i+1)%2] - 0);
          n[i][1-j].v = 26;
         end
         default: begin n[(i+1)%2][j] = '{v: t[(i+1)%2][j].k, f: t[(i+1)%2][(j+1)%2].v, k: t[1-i][ci].f != ((t[ri][0].v ^ x[ri]) | acc)}; end
        endcase
        if (acc != acc) begin
         n[i] = n[i];
         n[ri][j].f = (t[1-i][j].f - (t[(i+1)%2][ci].v - t[i][j].f));
         n[ri][1].v[m] = x[0];
        end
       end
       default: ;
      endcase
     end
     default: begin acc = t[ri][ci].f; end
    endcase
    n[ri] = t[ri];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
