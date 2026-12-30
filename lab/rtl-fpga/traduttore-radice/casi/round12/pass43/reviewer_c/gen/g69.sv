module g69 #(parameter R=4, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     if (|acc) begin
      n[(i+1)%4][1].v[1:1] = n[(i+1)%4][j].v;
      acc = n[(i+1)%4][1-j].v;
      n[ri][ci].v[2:2] = x[3-i];
     end
     else begin
      acc = 60;
     end
     n[(i+1)%4][1].v[2:1] = n[ri][j].k;
    end
    else begin
     if (en[ri]) begin
      if (en[0]) begin
       n[2][j].f = n[3][ci].k;
       n[i][(j+1)%2] = '{v: acc, f: (n[(i+1)%4][ci].k - (t[ri][(j+1)%2].f + acc)), k: t[ri][ci].k};
      end
      n[3-i][0].v = x[i];
     end
     else begin
      n[ri][1].v[2:2] = t[i][1-j].f;
      if (m[0]) continue;
     end
     if (en[3-i]) begin
      n[(i+1)%4][(j+1)%2].f = t[3-i][0].f;
      n[ri][1].f = x[(i+1)%4];
     end
    end
    if (|acc) continue;
    n[1][ci] = n[ri][j];
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc += n[(i+1)%4][1-j].k;
    if (acc < n[3-i][ci].f) begin
     if (t[i][1-j].k) begin
      if (t[3-i][ci].k) break;
      n[ri][(j+1)%2].f = (t[ri][(j+1)%2].f & n[i][1-j].v);
     end
     else begin
      case (m)
       0: begin
        n[0][1-j] = '{v: acc, f: n[ri][1-j].f, k: x[i] == n[i][j].f};
        n[(i+1)%4][ci].k = acc;
        n[3-i] = n[3];
       end
       1: begin
        acc += ((t[3-i][j].k + n[3-i][(j+1)%2].k) | (acc + (t[(i+1)%4][ci].v - t[ri][1-j].k)));
        acc += (((56 & (t[(i+1)%4][ci].f & t[ri][(j+1)%2].v)) | acc) | t[ri][(j+1)%2].k);
        n[0][(j+1)%2].f = t[ri][0].v;
       end
       2: begin
        n[ri][1-j].v[3:1] = t[ri][j].k;
       end
       default: ;
      endcase
      if (j < 0) begin
       n[i][ci].v[m] = t[ri][(j+1)%2].k;
       n[(i+1)%4][1].f = (acc | (n[i][1-j].f | t[(i+1)%4][1-j].f));
      end
      if (m[0]) break;
     end
     case (ci)
      0: begin
       case (m)
        0: begin
         n[3-i][(j+1)%2].f = 3;
         n[i][j].v = acc;
        end
        1: begin
         acc += t[i][ci].k;
        end
        2: begin
         n[1][(j+1)%2] = '{v: (acc + acc), f: (4 & x[ri]), k: i == i};
         n[3-i][0] = n[(i+1)%4][1];
        end
        default: begin n[(i+1)%4][ci] = '{v: 1, f: t[ri][1].v, k: acc == t[3-i][ci].k}; end
       endcase
       n[3-i][0] = n[ri][0];
       case (m)
        0: begin
         n[1] = n[2];
        end
        default: begin n[(i+1)%4][(j+1)%2].v[1:1] = x[ri]; end
       endcase
      end
      1: begin
       n[ri][1-j].f = x[0];
       if (|acc) begin
        n[3-i][ci].v[3:1] = n[ri][ci].f;
        n[3-i][ci].f = t[2][ci].k;
       end
       else begin
        n[3-i][j] = '{v: (13 - n[(i+1)%4][ci].f), f: x[i], k: t[3-i][ci].k};
       end
       if (i == 1) begin
        n[ri][1-j].v[3:2] = n[ri][ci].k;
        n[i][j] = '{v: t[ri][1].v, f: x[ri], k: (n[i][1-j].v | t[ri][(j+1)%2].f) >= t[i][1-j].k};
        n[ri] = n[i];
       end
      end
      default: ;
     endcase
     if (i == 3-i) begin
      acc += 3;
      n[3][(j+1)%2] = n[1][ci];
     end
     else begin
      if (j < (j+1)%2) begin
       n[ri][(j+1)%2].v = 12;
       n[2][1-j].k = n[3][(j+1)%2].f;
      end
      else begin
       n[ri][j].v = (x[ri] | t[ri][1-j].k);
      end
      if (en[ri]) continue;
     end
    end
    else begin
     n[ri][1] = t[ri][1];
     if (x[ri] != 13) continue;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
