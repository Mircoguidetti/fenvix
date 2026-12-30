module g66 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = n[ri][0].k;
    case (m)
     0: begin
      if (m[0]) continue;
     end
     1: begin
      if (j < ci%3) begin
       if (n[ri][1].v < t[ri][2-j].f) begin
        n[ri][j].k = (t[ri][(j+1)%3].f + (((t[1-i][ci%3].f - 1) & (n[0][(j+1)%3].f ^ x[ri])) + x[ri]));
        n[i][j] = t[(i+1)%2][2];
       end
       else begin
        n[1-i][j].f = acc;
        n[ri][ci%3].v = (acc + x[ri]);
        n[ri][ci%3].v[m] = t[1-i][2-j].v;
       end
       if ((acc | acc) >= x[(i+1)%2]) begin
        acc = acc;
       end
      end
      else begin
       if (m[0]) begin
        acc = x[ri];
       end
       case (n[1-i][0].f)
        0: begin
         acc += x[ri];
         n[ri][ci%3].f = x[ri];
        end
        1: begin
         n[1-i][(j+1)%3].f = n[1][2-j].f;
         n[ri][ci%3].f = x[1-i];
         n[ri][ci%3].v[m] = t[(i+1)%2][2-j].k;
        end
        default: ;
       endcase
       n[ri][(j+1)%3].v = 47;
      end
      case (n[1-i][j].f)
       0: begin
        n[i][ci%3] = n[ri][1];
        n[(i+1)%2][(j+1)%3].k = acc;
        if (x[i] != (n[1][j].v + x[i])) begin
         acc += t[i][2-j].f;
         n[i][2] = t[1-i][j];
        end
        else begin
         n[0][ci%3].v[10:5] = 4;
         n[1-i][0].k = x[(i+1)%2];
        end
       end
       1: begin
        if (en[1-i]) begin
         n[(i+1)%2][ci%3].v[m] = acc;
         n[ri][2].k = (n[i][ci%3].f & x[(i+1)%2]);
         n[ri][ci%3].v = t[0][2-j].v;
        end
        else begin
         n[ri][j].f = 6;
        end
       end
       default: begin n[ri][ci%3].v = t[1][(j+1)%3].f; end
      endcase
      if (i == i) begin
       if (t[ri][(j+1)%3].k) continue;
      end
      else begin
       if (m[0]) begin
        n[(i+1)%2][(j+1)%3] = t[ri][ci%3];
        n[i][2-j].v[9:4] = 62;
       end
       else begin
        n[ri][(j+1)%3] = '{v: x[1-i], f: 0, k: (t[ri][1].k | acc) == t[1-i][2].k};
        n[ri][j].v = t[1-i][(j+1)%3].v;
        acc = t[1-i][2-j].f;
       end
       if (m[0]) begin
        n[ri][ci%3].f = acc;
        n[ri] = n[ri];
        n[1-i][ci%3].f = n[1][ci%3].k;
       end
       else begin
        n[1-i][(j+1)%3] = '{v: x[(i+1)%2], f: 5, k: |acc};
        n[1-i][0].k = n[ri][ci%3].v;
        n[(i+1)%2][ci%3] = t[i][ci%3];
       end
      end
     end
     default: begin n[ri][j].f = 2; end
    endcase
    case (ci)
     0: begin
      n[ri][ci%3] = t[ri][j];
      n[1][(j+1)%3] = t[ri][ci%3];
     end
     1: begin
      n[i][(j+1)%3].f = 5;
      if (|acc) break;
     end
     2: begin
      case (m)
       0: begin
        case (t[1][2-j].f)
         0: begin
          n[(i+1)%2][ci%3].k = t[ri][ci%3].f;
          n[1-i][ci%3].v[11:7] = t[1-i][ci%3].k;
         end
         1: begin
          n[ri][2-j].v[m] = x[1-i];
          n[(i+1)%2][0].v = x[ri];
         end
         default: begin n[(i+1)%2][1].v = (n[ri][0].k + (acc | t[(i+1)%2][(j+1)%3].f)); end
        endcase
        case (m)
         0: begin
          n[ri][j] = t[ri][1];
          n[1-i][(j+1)%3] = n[1][j];
          n[1-i][0].v[1:0] = n[ri][ci%3].f;
         end
         default: ;
        endcase
        if (|acc) begin
         n[i][j].v = acc;
         n[ri][j] = t[ri][ci%3];
        end
        else begin
         n[ri][2-j].f = x[i];
        end
       end
       1: begin
        n[ri][(j+1)%3].v = n[ri][ci%3].k;
        case (m)
         0: begin
          n[ri][2-j].f = x[ri];
          n[1][(j+1)%3].v[1:0] = acc;
          n[ri][(j+1)%3].v[m] = (x[(i+1)%2] + 0);
         end
         1: begin
          n[ri][2-j].v = n[i][ci%3].f;
          n[(i+1)%2][ci%3].k = acc;
         end
         2: begin
          n[ri][j].k = acc;
          n[(i+1)%2][1].f = t[0][ci%3].k;
         end
         default: begin n[i][2-j] = '{v: 5, f: t[1-i][ci%3].k, k: t[(i+1)%2][(j+1)%3].v >= acc}; end
        endcase
        if (j < j) continue;
       end
       2: begin
        n[1-i][j] = n[(i+1)%2][ci%3];
       end
       default: ;
      endcase
      if (i == ri) begin
       if (11 < (t[(i+1)%2][2-j].k ^ (t[0][0].f & t[ri][1].f))) begin
        n[1-i][2].v[8:6] = 0;
        acc = acc;
       end
       else begin
        n[i][2].f = x[1-i];
        n[(i+1)%2][2-j].k = ((acc | x[ri]) ^ x[ri]);
       end
      end
     end
     default: begin n[ri][2-j].v[m] = n[ri][j].k; end
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (n[ri][(j+1)%3].f)
     0: begin
      if (|acc) break;
      case (ci)
       0: begin
        n[(i+1)%2][2].v = t[ri][ci%3].f;
        if (j < ci%3) begin
         n[ri][ci%3].v[m] = (0 ^ t[(i+1)%2][j].f);
        end
       end
       1: begin
        n[ri][2-j].v[11:9] = t[i][ci%3].k;
        if (|acc) begin
         n[1-i][(j+1)%3].v[1:1] = acc;
         n[1-i][2-j].v = (t[1-i][ci%3].f - (23 ^ t[ri][(j+1)%3].f));
         n[1-i][0].v = x[1-i];
        end
        if (en[i]) continue;
       end
       default: begin n[0][0].v[m] = t[(i+1)%2][ci%3].k; end
      endcase
      acc = x[ri];
     end
     1: begin
      case (ci)
       0: begin
        case (n[1-i][2].f)
         0: begin
          n[1-i][(j+1)%3].v = t[ri][ci%3].v;
         end
         1: begin
          n[1-i][1].f = x[ri];
         end
         2: begin
          n[ri][2-j].v = t[0][2-j].k;
          n[ri][ci%3] = t[ri][(j+1)%3];
          n[ri] = n[(i+1)%2];
         end
         default: ;
        endcase
        if (n[i][0].k) begin
         n[1-i] = n[(i+1)%2];
         n[ri][ci%3].k = t[ri][ci%3].f;
        end
        case (t[(i+1)%2][j].f)
         0: begin
          n[0][j].v[3:2] = t[ri][ci%3].f;
          n[ri][2-j].f = x[i];
          n[i][ci%3].v = (2 & t[1-i][j].v);
         end
         1: begin
          n[i][j] = n[i][ci%3];
          n[1-i][ci%3] = t[(i+1)%2][ci%3];
         end
         default: begin acc += x[1-i]; end
        endcase
       end
       default: begin n[1][2].v[4:3] = acc; end
      endcase
      acc = t[1][ci%3].k;
     end
     default: begin n[ri][ci%3].v = 62; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
