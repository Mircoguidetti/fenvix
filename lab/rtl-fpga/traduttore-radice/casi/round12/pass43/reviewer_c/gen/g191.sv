module g191 #(parameter R=4, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[3-i][3-j].k) begin
     case (t[3-i][ci].f)
      0: begin
       n[i][ci].k = 0;
      end
      1: begin
       if (x[1] != x[3-i]) begin
        n[(i+1)%4] = n[3-i];
       end
      end
      default: ;
     endcase
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     n[3-i][(j+1)%4].k = t[3-i][ci].k;
    end
    else begin
     if (m[0]) begin
      if (x[(i+1)%4] == acc) begin
       n[ri] = n[3-i];
       n[i][ci].v = t[ri][0].v;
       n[(i+1)%4][(j+1)%4] = '{v: t[i][0].v, f: t[3-i][1].v, k: en[3-i]};
      end
      if (en[1]) begin
       n[i][3-j].v = t[3][ci].f;
       n[i][3-j].v[8:6] = t[(i+1)%4][3-j].v;
      end
      else begin
       acc += (((t[3][(j+1)%4].v ^ (t[(i+1)%4][ci].v & t[ri][0].f)) ^ acc) | 7);
       n[0][ci] = n[i][0];
       n[(i+1)%4][(j+1)%4].v[m] = (t[3-i][ci].k - 1);
      end
     end
     else begin
      n[ri][(j+1)%4].v[m] = t[3-i][3-j].k;
      if (i == 3-i) break;
     end
     n[i][(j+1)%4].v[1:1] = ((t[ri][1].v ^ n[3-i][3-j].v) + 1);
     case (m)
      0: begin
       if (j < j) begin
        n[ri][j].v[10:3] = t[(i+1)%4][ci].f;
        n[ri][ci] = t[ri][(j+1)%4];
       end
       n[i] = t[3];
       n[ri][ci] = '{v: t[ri][3-j].k, f: t[(i+1)%4][3-j].f, k: m[0]};
      end
      1: begin
       if (t[i][j].k) begin
        acc += x[i];
        n[(i+1)%4][(j+1)%4].v[13:10] = t[3-i][3-j].k;
       end
       else begin
        n[1][1].k = t[i][1].f;
        n[3][ci] = t[3-i][(j+1)%4];
        n[ri][3-j].v[m] = t[i][j].v;
       end
      end
      2: begin
       if (i == ri) begin
        n[3][0].f = x[1];
        n[ri][3-j].v[6:6] = t[3-i][3-j].v;
       end
       if (j < ci) begin
        n[3][j].f = (x[i] & t[ri][j].v);
       end
       else begin
        n[1][ci].v[3:0] = t[ri][(j+1)%4].k;
        n[3-i] = t[1];
       end
      end
      default: ;
     endcase
    end
    n[(i+1)%4][ci].k = x[ri];
    if (j < 3) begin
     n[ri][ci] = t[ri][ci];
     n[(i+1)%4][(j+1)%4] = '{v: n[(i+1)%4][ci].f, f: (acc & n[ri][3-j].k), k: m[0]};
     case (t[ri][(j+1)%4].f)
      0: begin
       acc += 51;
      end
      1: begin
       n[ri][ci] = t[i][3-j];
       n[(i+1)%4][3-j].f = n[(i+1)%4][3-j].k;
      end
      default: begin n[ri][3].v = t[1][(j+1)%4].v; end
     endcase
    end
    else begin
     if (m[0]) begin
      if (m[0]) begin
       acc = (x[i] | t[ri][ci].v);
       acc += t[(i+1)%4][j].k;
      end
      else begin
       n[ri][j].v = (((t[0][3-j].k - x[ri]) & x[1]) + acc);
      end
      n[3-i][ci].k = 0;
     end
     else begin
      if (m[0]) begin
       acc += (x[i] ^ t[ri][(j+1)%4].f);
      end
     end
     acc += acc;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
