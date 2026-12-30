module g124 #(parameter R=3, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      if (i == (i+1)%3) begin
       n[0][ci].f = x[(i+1)%3];
      end
      else begin
       if (m[0]) begin
        n[i][j].v[m] = t[(i+1)%3][ci].k;
        n[2-i] = t[(i+1)%3];
        acc = 60;
       end
       n[ri%3][0].v[1:1] = 0;
       n[1][(j+1)%4].f = acc;
      end
      if (n[1][j].k != n[ri%3][j].k) begin
       n[i][j].v = t[1][ci].v;
      end
      else begin
       if (|acc) begin
        n[2-i][3-j].k = t[0][(j+1)%4].v;
       end
       else begin
        n[ri%3][3-j].k = n[ri%3][3-j].f;
        n[i][3-j].k = ((t[ri%3][ci].k - (((acc | n[i][1].f) | t[0][3].k) - acc)) - x[ri%3]);
        n[ri%3][(j+1)%4].v = acc;
       end
      end
      if (en[i]) begin
       n[(i+1)%3][ci].v[m] = t[(i+1)%3][3].f;
       if (t[i][(j+1)%4].k) continue;
      end
     end
     default: begin n[i][(j+1)%4].k = t[i][0].v; end
    endcase
    case (ci)
     0: begin
      case (t[ri%3][(j+1)%4].f)
       0: begin
        n[i][ci].f = 5;
        if (m[0]) begin
         acc += x[2];
        end
       end
       1: begin
        if (j < (j+1)%4) begin
         acc += 8;
         n[0][j].v[m] = 1;
         n[(i+1)%3][(j+1)%4] = t[ri%3][j];
        end
        else begin
         n[i][3-j].v = x[2-i];
        end
        n[2][ci].v = n[2][ci].f;
        n[i][j].v[3:3] = ((x[i] - t[i][3].v) & t[2][3-j].k);
       end
       2: begin
        case (ci)
         0: begin
          n[i][1].v[3:2] = x[(i+1)%3];
         end
         default: begin n[(i+1)%3][3-j].f = ((n[i][3-j].k ^ t[(i+1)%3][0].f) - (x[ri%3] + t[ri%3][ci].k)); end
        endcase
       end
       default: ;
      endcase
     end
     1: begin
      if (i == i) begin
       n[1][ci].v[m] = 1;
       acc += (t[ri%3][2].f | t[(i+1)%3][ci].f);
      end
      else begin
       n[i][(j+1)%4].k = acc;
       case (m)
        0: begin
         n[ri%3][3-j] = '{v: (x[ri%3] | x[0]), f: acc, k: x[i] != t[(i+1)%3][0].v};
         n[2-i][j].v = t[ri%3][ci].f;
         n[0][ci].v[m] = n[2-i][ci].k;
        end
        default: begin n[(i+1)%3][ci] = '{v: n[0][(j+1)%4].f, f: x[(i+1)%3], k: i == ri%3}; end
       endcase
       n[ri%3][j].v[m] = 1;
      end
      case (t[2][3-j].f)
       0: begin
        case (t[i][ci].f)
         0: begin
          n[2-i][(j+1)%4].v[m] = 1;
          n[ri%3][2].k = 1;
          n[2-i][ci].k = t[1][0].v;
         end
         1: begin
          n[2-i][ci].f = (x[0] + 0);
          n[2-i][ci].v[m] = t[2-i][j].v;
          n[i][ci].k = n[2-i][3-j].v;
         end
         2: begin
          n[i][j] = '{v: t[ri%3][ci].k, f: x[i], k: x[ri%3] >= acc};
          n[ri%3][1].v = t[(i+1)%3][3-j].k;
          n[ri%3][3-j].f = (x[i] | t[1][3-j].v);
         end
         default: ;
        endcase
       end
       default: begin n[(i+1)%3][2].v = x[ri%3]; end
      endcase
     end
     default: begin n[i][ci] = t[2-i][ci]; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
