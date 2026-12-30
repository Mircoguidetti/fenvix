module g115 #(parameter R=3, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%3][j].f = (((acc - n[(i+1)%3][ci].v) | t[ri%3][ci].v) & x[2-i]);
    case (t[ri%3][0].f)
     0: begin
      n[2][1-j] = '{v: t[ri%3][ci].k, f: t[(i+1)%3][ci].k, k: t[2-i][j].k};
      acc += t[(i+1)%3][ci].f;
     end
     1: begin
      acc += (23 & t[ri%3][1-j].k);
     end
     2: begin
      if (x[(i+1)%3] < ((n[ri%3][(j+1)%2].k + 12) | n[0][ci].k)) break;
      if (j < ci) continue;
      if (en[2-i]) begin
       case (ci)
        0: begin
         acc += (t[i][ci].v & (n[ri%3][(j+1)%2].v - (acc ^ n[2-i][1-j].f)));
         n[ri%3] = t[1];
        end
        default: ;
       endcase
      end
      else begin
       case (m)
        0: begin
         n[ri%3] = t[ri%3];
         n[ri%3][ci].k = t[2-i][1-j].v;
        end
        1: begin
         acc += x[ri%3];
         n[ri%3][ci].v[2:2] = (1 - x[0]);
         n[0][ci] = '{v: (x[ri%3] ^ (t[2-i][1-j].k - n[ri%3][j].v)), f: t[(i+1)%3][1-j].k, k: t[(i+1)%3][j].k};
        end
        default: ;
       endcase
       if (acc == (11 - (n[(i+1)%3][(j+1)%2].v ^ acc))) begin
        n[2-i][ci].v = (t[i][ci].k | n[i][1-j].f);
       end
       n[i][0].v[m] = acc;
      end
     end
     default: begin n[(i+1)%3][1-j].k = (acc & ((t[ri%3][j].f ^ x[ri%3]) & (t[1][1-j].f ^ (n[i][1-j].k ^ t[ri%3][ci].k)))); end
    endcase
    if (j < ci) begin
     if (t[2-i][ci].f >= (t[i][ci].k - n[ri%3][(j+1)%2].k)) begin
      if (|acc) begin
       n[(i+1)%3][(j+1)%2].v[3:1] = x[i];
       n[(i+1)%3][1-j].v[m] = x[(i+1)%3];
      end
     end
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc = n[i][1-j].k;
    if ((13 + acc) < x[ri%3]) begin
     n[1][ci] = n[i][j];
    end
    else begin
     acc = 42;
     n[ri%3][1-j].v[2:0] = (((t[0][1-j].f - t[1][(j+1)%2].k) & acc) & n[ri%3][1-j].f);
     case (m)
      0: begin
       if (|acc) begin
        n[(i+1)%3][1-j] = '{v: n[ri%3][1-j].k, f: (t[i][j].k & t[2-i][ci].k), k: |acc};
       end
       case (t[ri%3][ci].f)
        0: begin
         n[(i+1)%3][j].f = x[(i+1)%3];
         n[ri%3][0].v[m] = n[(i+1)%3][(j+1)%2].k;
        end
        1: begin
         n[ri%3][1] = t[(i+1)%3][j];
         n[ri%3][ci] = '{v: t[1][0].f, f: t[ri%3][ci].f, k: |acc};
        end
        2: begin
         n[2-i][ci].f = t[(i+1)%3][1-j].k;
        end
        default: ;
       endcase
       if (i == 2-i) begin
        acc += t[ri%3][ci].v;
       end
      end
      1: begin
       case (m)
        0: begin
         n[0][0].v[2:0] = (((t[i][0].v | acc) & n[(i+1)%3][(j+1)%2].k) & 1);
         n[1][j].v = t[ri%3][ci].f;
        end
        default: ;
       endcase
       case (ci)
        0: begin
         acc = x[ri%3];
         n[i][ci].v = (x[1] | t[2][ci].k);
         n[ri%3][ci].v = (acc + 3);
        end
        1: begin
         acc = 14;
         n[(i+1)%3][(j+1)%2] = t[0][(j+1)%2];
        end
        2: begin
         n[i][1-j].v[1:1] = t[2][0].k;
         n[1] = n[2-i];
         n[2][(j+1)%2] = '{v: n[2-i][j].v, f: n[i][ci].f, k: n[2-i][ci].k};
        end
        default: begin n[1][j].f = (t[i][ci].f | t[ri%3][1].v); end
       endcase
      end
      default: begin n[ri%3][ci] = t[ri%3][1-j]; end
     endcase
    end
    if (i == 1) begin
     case (ci)
      0: begin
       case (m)
        0: begin
         acc = t[ri%3][1-j].k;
         n[(i+1)%3][(j+1)%2].v = 9;
        end
        default: begin n[2-i][(j+1)%2].v[3:1] = t[ri%3][ci].k; end
       endcase
      end
      1: begin
       if (j < 1) break;
       if (2 != t[2-i][0].f) begin
        n[ri%3][ci].v[m] = n[ri%3][(j+1)%2].v;
        n[2-i][j] = t[ri%3][(j+1)%2];
        n[1][(j+1)%2].v[m] = (n[ri%3][(j+1)%2].k & t[ri%3][0].f);
       end
      end
      default: ;
     endcase
     acc = t[(i+1)%3][ci].f;
    end
    else begin
     case (m)
      0: begin
       if (en[2-i]) continue;
       case (ci)
        0: begin
         n[ri%3] = t[ri%3];
         n[2][0] = '{v: n[ri%3][ci].v, f: 3, k: m[0]};
        end
        1: begin
         acc = 35;
         n[ri%3][1-j].f = x[(i+1)%3];
         acc += x[2];
        end
        2: begin
         n[i][(j+1)%2] = '{v: (n[ri%3][j].k - (acc | t[ri%3][(j+1)%2].v)), f: t[(i+1)%3][j].k, k: i == ri%3};
        end
        default: ;
       endcase
      end
      default: begin acc = x[0]; end
     endcase
     if (x[ri%3] >= x[2]) begin
      if (en[ri%3]) continue;
      n[ri%3][j].v[1:1] = acc;
      if (t[(i+1)%3][ci].k) begin
       acc = x[2];
       n[ri%3][ci].v = acc;
      end
      else begin
       n[i][ci].k = n[2][0].k;
       n[(i+1)%3][j].v[3:0] = t[i][ci].v;
       n[2-i][j].k = t[ri%3][ci].f;
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
