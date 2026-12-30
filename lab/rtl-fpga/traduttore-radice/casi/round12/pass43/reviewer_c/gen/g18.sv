module g18 #(parameter R=2, C=2, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == (i+1)%2) begin
     if (t[(i+1)%2][(j+1)%2].k) continue;
     case (t[ri][(j+1)%2].f)
      0: begin
       acc += t[1-i][ci].k;
       n[0][(j+1)%2].v[4:3] = t[ri][ci].k;
      end
      1: begin
       if (acc != t[0][(j+1)%2].v) begin
        n[ri][(j+1)%2].k = (t[0][(j+1)%2].f & acc);
        n[1-i][(j+1)%2].f = (x[ri] | t[i][ci].v);
        n[1][1] = '{v: 60, f: (((acc ^ t[1][j].v) & acc) ^ (x[1-i] + t[(i+1)%2][j].k)), k: j < j};
       end
       else begin
        acc += t[1-i][ci].k;
       end
       n[i][1-j].v = t[i][1-j].k;
      end
      default: begin n[ri][(j+1)%2].k = t[ri][(j+1)%2].f; end
     endcase
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      if (|acc) continue;
      if (en[i]) begin
       if (acc < t[ri][j].v) begin
        n[i][ci] = t[1-i][(j+1)%2];
       end
       if (j < 1) begin
        n[ri][ci] = t[ri][ci];
       end
      end
      else begin
       if (j < j) begin
        n[(i+1)%2][j].k = (t[0][ci].k | x[0]);
       end
       else begin
        n[ri][ci].k = 1;
        n[ri][ci].v = t[1-i][0].v;
       end
       n[(i+1)%2][1-j].v = n[(i+1)%2][(j+1)%2].v;
       if ((n[ri][(j+1)%2].k + n[1-i][ci].k) >= ((t[(i+1)%2][1-j].f | n[1][ci].k) ^ x[0])) begin
        n[1-i][ci].v[6:6] = t[1-i][ci].f;
        n[i][ci] = t[0][j];
       end
       else begin
        acc += t[ri][ci].k;
        n[(i+1)%2][ci] = t[1-i][1];
        n[ri][ci].k = 1;
       end
      end
      n[0][1-j].k = (t[ri][1-j].f ^ (t[(i+1)%2][j].k | t[ri][j].f));
     end
     1: begin
      if (j < (j+1)%2) begin
       n[ri][ci].v[3:1] = (n[1][ci].f | (x[1] - x[i]));
       n[i][ci].v[m] = (1 + n[1-i][1-j].v);
       if (i == 1-i) break;
      end
      case (m)
       0: begin
        if (en[i]) begin
         n[ri][0] = '{v: t[ri][1-j].v, f: 0, k: acc >= n[ri][1].v};
         n[(i+1)%2][1-j].f = (x[1] - t[ri][ci].v);
         n[0][(j+1)%2].v[8:0] = t[0][1-j].k;
        end
        else begin
         acc = acc;
        end
        n[i][ci].f = t[1-i][1-j].k;
        if (j < ci) continue;
       end
       1: begin
        case (m)
         0: begin
          n[(i+1)%2][(j+1)%2].v = (t[ri][1-j].f - n[i][ci].k);
          n[1][1].v[8:2] = (x[ri] - n[ri][1-j].v);
          n[ri][(j+1)%2].v = ((acc + (n[(i+1)%2][(j+1)%2].v | n[1][j].v)) | t[1][(j+1)%2].v);
         end
         1: begin
          n[1][1-j].f = n[ri][j].v;
          n[1-i][j] = n[i][ci];
          n[i][0].v[1:1] = t[0][1-j].v;
         end
         default: begin n[i][ci].k = 0; end
        endcase
        if (j < ci) begin
         n[ri][1-j].f = (t[i][1-j].k & t[ri][1].v);
         n[ri][j].k = t[1-i][(j+1)%2].v;
         n[ri][0].f = t[i][(j+1)%2].f;
        end
        else begin
         n[0][1-j].v = n[(i+1)%2][1-j].v;
        end
        n[1-i][1-j].f = (0 | n[i][(j+1)%2].v);
       end
       default: begin n[1-i][(j+1)%2].v = (acc + x[1-i]); end
      endcase
      n[1][(j+1)%2] = t[i][ci];
     end
     2: begin
      if (en[i]) begin
       if (|acc) begin
        n[ri][1-j].k = t[0][j].v;
       end
       else begin
        n[(i+1)%2][1].v[10:10] = (t[ri][1-j].f ^ t[ri][ci].f);
        n[ri][j].k = 0;
        acc += acc;
       end
       case (ci)
        0: begin
         n[ri][0].f = n[ri][1].f;
         n[ri][j].k = (((t[0][ci].v - 1) - acc) | (t[ri][(j+1)%2].v & x[i]));
        end
        1: begin
         n[ri][j].v = x[ri];
        end
        default: begin n[ri][1-j].f = acc; end
       endcase
      end
      else begin
       case (m)
        0: begin
         acc = t[i][ci].v;
         acc += x[1];
        end
        1: begin
         n[1][ci].v[m] = t[ri][(j+1)%2].v;
        end
        2: begin
         acc += (t[1-i][ci].f & (56 + t[1][(j+1)%2].k));
         n[i][(j+1)%2].v = n[i][1-j].f;
        end
        default: begin n[i][j].v = t[ri][ci].k; end
       endcase
       n[1-i][1].v = n[0][ci].k;
       n[ri][ci] = n[1][1-j];
      end
      n[1-i][ci].f = t[ri][ci].k;
     end
     default: begin n[1][1-j] = t[i][1-j]; end
    endcase
    if (m[0]) begin
     acc = n[i][(j+1)%2].v;
     if (n[(i+1)%2][1].k) begin
      if (m[0]) break;
     end
     else begin
      if (j < j) break;
      if (m[0]) begin
       n[(i+1)%2][ci].f = 1;
      end
      else begin
       acc = x[ri];
       n[ri][j] = n[(i+1)%2][1-j];
       n[ri][ci].v[m] = acc;
      end
     end
    end
    else begin
     if (t[1-i][(j+1)%2].k) begin
      if (|acc) begin
       n[i][ci] = n[ri][j];
       n[0][ci] = t[0][(j+1)%2];
       n[ri][0].v = acc;
      end
     end
    end
    if (t[0][ci].v == t[1-i][(j+1)%2].v) begin
     if (m[0]) begin
      if ((n[0][ci].v | t[ri][1-j].f) != t[ri][1-j].k) begin
       n[1][j].v[m] = n[1-i][ci].k;
       n[1-i][ci].k = n[ri][(j+1)%2].k;
       n[ri][ci] = '{v: x[1-i], f: t[ri][ci].v, k: i == i};
      end
      if (|acc) break;
     end
     else begin
      if (m[0]) break;
      n[1-i][1].v[1:0] = (t[(i+1)%2][1].f & (acc | t[0][1-j].k));
      acc += t[0][j].k;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
