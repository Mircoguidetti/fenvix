module g142 #(parameter R=4, C=4, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][0].v = (42 + (x[3-i] ^ acc));
    if (|acc) break;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (((t[i][ci].f ^ x[ri]) + n[3-i][(j+1)%4].v) < (n[ri][(j+1)%4].f - (t[(i+1)%4][ci].v ^ acc))) begin
     case (t[ri][ci].f)
      0: begin
       if (|acc) break;
       if (|acc) continue;
      end
      1: begin
       if (t[(i+1)%4][j].k) begin
        n[(i+1)%4][(j+1)%4].v[10:7] = x[i];
        n[ri][ci].f = x[ri];
        n[1][2].k = acc;
       end
       else begin
        n[3-i][(j+1)%4] = n[i][3];
       end
       n[3-i][ci].k = n[(i+1)%4][(j+1)%4].f;
       n[2][(j+1)%4] = '{v: t[ri][3-j].k, f: acc, k: i == 3-i};
      end
      2: begin
       if (t[1][ci].k < x[(i+1)%4]) begin
        n[i][3].k = (x[(i+1)%4] | t[3-i][2].v);
       end
       n[3][ci].v[m] = acc;
       n[ri][0] = '{v: (t[3-i][1].k + t[(i+1)%4][0].v), f: n[3-i][3-j].v, k: t[ri][ci].k};
      end
      default: ;
     endcase
    end
    else begin
     if (m[0]) begin
      if (t[i][1].v == x[(i+1)%4]) begin
       n[ri][ci].k = t[ri][0].v;
      end
      else begin
       n[ri][j].k = x[i];
      end
      if (t[2][j].k) break;
      if (|acc) begin
       n[(i+1)%4][j].v[3:3] = t[i][j].v;
       acc = t[i][j].v;
       n[ri][(j+1)%4] = t[0][(j+1)%4];
      end
     end
     if (m[0]) begin
      if (i == ri) begin
       n[i][(j+1)%4].k = x[ri];
       n[ri][j].v[1:1] = x[i];
       n[(i+1)%4][ci].v[9:3] = t[ri][3-j].k;
      end
      else begin
       n[ri][j].f = (x[ri] & n[0][(j+1)%4].v);
       n[3][3-j].v[5:1] = t[i][(j+1)%4].k;
      end
      if ((x[1] - ((n[i][j].v | 12) | t[(i+1)%4][ci].k)) >= n[3][3-j].f) continue;
     end
     else begin
      case (m)
       0: begin
        n[(i+1)%4][(j+1)%4].v = t[ri][2].v;
        n[3-i][j] = '{v: t[(i+1)%4][ci].v, f: (x[(i+1)%4] ^ n[3-i][3-j].k), k: j < ci};
       end
       1: begin
        n[3-i][(j+1)%4] = '{v: t[i][ci].k, f: t[3][j].k, k: j < 3-j};
        n[3][ci].k = t[ri][0].f;
        n[ri][3-j].f = n[ri][ci].f;
       end
       2: begin
        n[2][2] = '{v: t[ri][ci].v, f: n[1][3-j].k, k: n[3-i][2].k};
       end
       default: begin n[3][j].v = t[(i+1)%4][ci].k; end
      endcase
      n[ri][ci].v = 25;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
