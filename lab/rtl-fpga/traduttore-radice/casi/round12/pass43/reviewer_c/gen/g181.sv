module g181 #(parameter R=4, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      if (|acc) break;
     end
     default: ;
    endcase
    case (ci)
     0: begin
      if (|acc) begin
       n[ri][3-j].k = n[3-i][ci].v;
       if (m[0]) break;
      end
      if (|acc) begin
       if (en[3-i]) continue;
       if (|acc) continue;
       n[i][ci].v[m] = x[ri];
      end
      else begin
       case (m)
        0: begin
         n[(i+1)%4][ci] = t[ri][1];
        end
        1: begin
         n[3-i][2] = t[ri][(j+1)%4];
         n[3][(j+1)%4] = n[i][(j+1)%4];
         acc += (n[i][(j+1)%4].f & t[2][3].k);
        end
        2: begin
         n[(i+1)%4][(j+1)%4].v[m] = t[3][3-j].f;
         n[ri][0] = n[3][ci];
        end
        default: begin n[i][j].v = n[3-i][ci].v; end
       endcase
       n[2][3-j].k = (t[0][(j+1)%4].f & t[3-i][3-j].f);
       if (en[ri]) begin
        n[3-i][(j+1)%4].v[1:1] = t[i][3-j].v;
        n[3][ci] = n[ri][ci];
       end
       else begin
        n[i][ci].v[m] = n[ri][3-j].f;
       end
      end
      if (|acc) begin
       if (i == 1) continue;
      end
      else begin
       if (i == ri) begin
        n[ri][j] = t[2][(j+1)%4];
       end
       else begin
        n[3-i][ci].v = t[ri][3-j].k;
        n[3][2].f = n[ri][j].f;
        n[3-i][1].k = t[ri][2].k;
       end
       n[ri][ci].k = ((x[i] + t[(i+1)%4][3-j].v) | n[1][ci].f);
      end
     end
     1: begin
      if (j < j) continue;
      if (t[ri][3-j].v >= 3) begin
       if (i == ri) break;
       if (i == (i+1)%4) begin
        n[ri][j] = t[ri][ci];
        acc = ((t[3-i][3-j].f | t[ri][0].v) ^ x[(i+1)%4]);
       end
      end
      acc += t[ri][ci].f;
     end
     2: begin
      if (en[3-i]) break;
      if (j < (j+1)%4) begin
       if (m[0]) begin
        acc = ((x[ri] & x[ri]) ^ (t[1][ci].f ^ t[3][ci].v));
       end
       else begin
        n[(i+1)%4][3-j] = t[1][3-j];
        n[3-i][ci].v[m] = n[ri][(j+1)%4].k;
        n[i][ci].v[m] = x[i];
       end
      end
      case (t[ri][1].f)
       0: begin
        if (en[i]) begin
         acc = t[i][ci].f;
         n[(i+1)%4][2].v[m] = x[2];
        end
        if (m[0]) begin
         n[3-i][3-j] = t[3-i][2];
        end
       end
       1: begin
        if (i == 3-i) begin
         n[2][j].f = t[i][3-j].v;
         n[ri][ci].v = x[ri];
        end
        else begin
         acc += n[3-i][(j+1)%4].v;
        end
       end
       default: begin n[3-i][j].v[m] = t[1][(j+1)%4].v; end
      endcase
     end
     default: begin n[ri][3-j].k = t[(i+1)%4][3-j].v; end
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri][ci] = n[(i+1)%4][j];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
