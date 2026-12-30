module g88 #(parameter R=3, C=2, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[ri%3]) begin
     if (i == 2-i) begin
      if (t[(i+1)%3][0].f == n[ri%3][ci].v) begin
       n[2][ci] = n[(i+1)%3][j];
      end
      else begin
       n[i][j] = t[i][1-j];
       n[2-i][0].k = t[ri%3][(j+1)%2].f;
      end
      n[ri%3][1] = t[ri%3][1];
      case (m)
       0: begin
        n[i][ci] = '{v: t[(i+1)%3][ci].v, f: n[2][ci].f, k: j < ci};
        acc = (t[2-i][j].k & t[(i+1)%3][ci].k);
       end
       1: begin
        n[2][ci] = t[2-i][1-j];
        n[1][ci].k = t[2][1-j].k;
        n[ri%3] = t[i];
       end
       2: begin
        n[ri%3][1].k = t[0][(j+1)%2].f;
        acc += t[i][(j+1)%2].k;
       end
       default: ;
      endcase
     end
     else begin
      n[2-i][(j+1)%2] = '{v: x[1], f: x[ri%3], k: i == i};
      n[ri%3][1-j].f = ((n[2-i][ci].f ^ 4) + t[ri%3][0].v);
      n[i][j].f = acc;
     end
    end
    else begin
     case (ci)
      0: begin
       acc += t[ri%3][ci].f;
       if (en[i]) begin
        n[ri%3][(j+1)%2].v[1:1] = n[2][ci].f;
       end
       else begin
        n[2-i] = t[i];
        n[ri%3][ci].f = (t[ri%3][(j+1)%2].v ^ t[ri%3][(j+1)%2].k);
       end
      end
      default: begin n[i][ci].k = t[(i+1)%3][j].v; end
     endcase
     n[(i+1)%3][ci].v[7:6] = t[2-i][(j+1)%2].f;
    end
    if (i == 2-i) begin
     case (m)
      0: begin
       n[i][ci] = '{v: t[ri%3][1].k, f: t[ri%3][(j+1)%2].f, k: i == ri%3};
       if (i == (i+1)%3) begin
        n[ri%3][0].v[m] = n[(i+1)%3][j].f;
        acc += (n[ri%3][ci].k & n[i][1-j].v);
        n[(i+1)%3][0].k = (0 | x[ri%3]);
       end
       else begin
        acc += x[i];
        n[i][ci] = '{v: x[i], f: (t[i][ci].k ^ t[ri%3][ci].f), k: m[0]};
        n[ri%3][1].f = acc;
       end
      end
      1: begin
       acc += (x[2-i] - t[ri%3][0].v);
       if (j < ci) begin
        n[i][ci].v = n[ri%3][(j+1)%2].k;
        n[ri%3][ci].v[4:3] = x[2-i];
       end
       else begin
        n[ri%3][ci].f = t[ri%3][1-j].k;
        n[2-i][ci].v[2:2] = (t[ri%3][0].k + 0);
        n[ri%3][ci].v[5:3] = t[ri%3][1-j].f;
       end
       if (j < ci) begin
        n[ri%3][j].v[m] = acc;
        n[i][ci].v[m] = n[ri%3][1-j].f;
        n[ri%3] = n[2-i];
       end
      end
      2: begin
       if (|acc) continue;
       n[(i+1)%3][ci].v = t[2-i][ci].f;
      end
      default: ;
     endcase
     n[(i+1)%3][1].k = t[(i+1)%3][(j+1)%2].f;
     if (i == ri%3) begin
      if (m[0]) begin
       n[ri%3][ci].k = (acc - t[(i+1)%3][(j+1)%2].k);
       n[2][ci] = t[2][0];
       n[2-i][j].k = t[i][1].f;
      end
      else begin
       n[ri%3][j].f = (x[(i+1)%3] & t[ri%3][0].v);
      end
      n[i][ci].v = t[i][(j+1)%2].k;
      if (i == 2-i) begin
       n[ri%3][j].v = t[1][ci].k;
       n[i][ci].v = t[2-i][ci].v;
       n[2-i][ci].v = t[ri%3][1-j].k;
      end
      else begin
       acc += (n[2-i][1-j].k + t[(i+1)%3][ci].v);
      end
     end
    end
    else begin
     n[2-i][1] = t[(i+1)%3][ci];
     acc = t[2][ci].f;
     if (j < (j+1)%2) begin
      if (t[2-i][1-j].k) begin
       n[0][1-j].k = x[i];
      end
     end
    end
    if (|acc) begin
     if (j < ci) begin
      if (en[ri%3]) begin
       n[ri%3][(j+1)%2] = t[2-i][j];
       n[ri%3][ci] = '{v: x[i], f: n[(i+1)%3][j].k, k: t[ri%3][ci].k};
       n[ri%3][1].k = 0;
      end
     end
     n[2-i][j].v[m] = 0;
     if (|acc) break;
    end
    else begin
     if (15 >= t[i][0].v) begin
      if (t[(i+1)%3][ci].k) begin
       n[i][ci].k = t[2][ci].v;
       n[2-i][ci].k = n[(i+1)%3][(j+1)%2].f;
      end
     end
     else begin
      n[ri%3][(j+1)%2].f = n[(i+1)%3][ci].k;
      if (m[0]) begin
       n[0][ci].v[1:1] = n[i][0].v;
       n[2-i][ci].k = ((((t[2-i][ci].k ^ t[2-i][ci].k) & t[2-i][j].v) + t[2-i][(j+1)%2].f) & t[(i+1)%3][j].f);
      end
      else begin
       n[2-i][j] = t[i][j];
       n[ri%3][0].f = t[ri%3][0].k;
       n[i][0] = t[ri%3][1];
      end
      case (m)
       0: begin
        n[0][ci] = t[ri%3][1];
        n[1][ci].v[m] = t[1][1-j].f;
       end
       default: begin n[ri%3][0].f = 3; end
      endcase
     end
     if (3 != t[(i+1)%3][ci].v) continue;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
