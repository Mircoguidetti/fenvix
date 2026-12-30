module g92 #(parameter R=3, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri%3]) begin
     if (n[ri%3][ci].k) begin
      if (en[2]) begin
       n[i][1] = '{v: t[2-i][ci].f, f: n[ri%3][1].k, k: |acc};
       n[2-i][ci] = n[ri%3][3-j];
      end
      else begin
       n[i][ci].f = x[2-i];
       n[ri%3][(j+1)%4] = '{v: n[i][ci].f, f: x[1], k: m[0]};
       n[ri%3][ci].k = acc;
      end
     end
     else begin
      n[(i+1)%3][3-j].f = n[(i+1)%3][ci].f;
      if (|acc) begin
       n[ri%3][(j+1)%4].v[6:4] = t[i][2].k;
       acc = 8;
       n[0] = t[i];
      end
      else begin
       n[i][ci] = t[2-i][ci];
       n[(i+1)%3][j].f = (t[1][3].k ^ acc);
      end
      if (i == i) begin
       n[(i+1)%3][ci].f = acc;
      end
     end
     case (n[2-i][0].f)
      0: begin
       n[i] = n[i];
       case (m)
        0: begin
         n[(i+1)%3][3-j].v[m] = x[(i+1)%3];
         n[1][j].v = x[ri%3];
         n[2][ci].k = (t[ri%3][ci].k - t[ri%3][ci].f);
        end
        default: begin n[ri%3][3].f = t[(i+1)%3][ci].k; end
       endcase
       if (m[0]) begin
        acc += (acc | t[1][3-j].f);
       end
       else begin
        n[ri%3][ci] = '{v: acc, f: (t[ri%3][3-j].v & n[2][(j+1)%4].k), k: |acc};
        n[ri%3][3-j].v[m] = x[(i+1)%3];
       end
      end
      default: ;
     endcase
     if (t[1][ci].k) begin
      n[2-i] = n[ri%3];
      case (t[1][2].f)
       0: begin
        n[i][0] = '{v: 35, f: t[ri%3][1].f, k: t[i][ci].k};
        n[2-i][(j+1)%4] = t[(i+1)%3][ci];
       end
       1: begin
        n[ri%3][ci] = n[(i+1)%3][2];
        n[(i+1)%3][3].f = t[(i+1)%3][3-j].f;
        n[1][ci].k = t[ri%3][ci].k;
       end
       2: begin
        n[i][3-j].v = t[ri%3][3-j].f;
        n[0][(j+1)%4].k = t[2-i][j].v;
       end
       default: ;
      endcase
     end
     else begin
      case (ci)
       0: begin
        n[ri%3][ci].v[13:7] = x[2-i];
        n[i][ci].f = n[i][1].f;
       end
       1: begin
        n[2-i][ci] = n[ri%3][j];
        n[1][3-j].v = x[2];
       end
       2: begin
        acc = t[(i+1)%3][j].f;
       end
       default: ;
      endcase
     end
    end
    if (|acc) break;
    if (t[ri%3][ci].k) begin
     if (i == 2-i) begin
      if (i == 2-i) begin
       n[2-i][j] = '{v: (n[(i+1)%3][j].f - t[2-i][ci].v), f: x[2-i], k: |acc};
      end
      n[ri%3][3].v[11:0] = (n[0][ci].k | t[i][(j+1)%4].v);
     end
     else begin
      case (m)
       0: begin
        n[2-i][(j+1)%4] = t[i][j];
        n[i][j].f = t[i][1].v;
        n[ri%3][ci].v = t[(i+1)%3][3-j].f;
       end
       default: ;
      endcase
     end
     if (n[ri%3][ci].k >= n[(i+1)%3][(j+1)%4].v) continue;
     n[ri%3] = n[2-i];
    end
    else begin
     case (n[i][3].f)
      0: begin
       if (t[i][(j+1)%4].k) begin
        n[2-i][ci].f = n[2-i][ci].v;
       end
       else begin
        acc += x[2];
       end
       n[ri%3][0].v = t[0][ci].v;
      end
      1: begin
       if (|acc) continue;
       n[i][ci].v = t[i][j].v;
       if (t[ri%3][ci].k) begin
        acc = x[ri%3];
       end
      end
      default: ;
     endcase
     n[(i+1)%3][(j+1)%4].v = n[(i+1)%3][3-j].f;
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if ((t[ri%3][(j+1)%4].f & (t[(i+1)%3][ci].f & ((t[ri%3][(j+1)%4].f + acc) + (x[1] - t[(i+1)%3][ci].k)))) < n[(i+1)%3][2].f) continue;
    n[ri%3][ci].k = t[ri%3][j].v;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
