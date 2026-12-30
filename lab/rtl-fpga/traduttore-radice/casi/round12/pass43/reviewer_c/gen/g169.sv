module g169 #(parameter R=3, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri%3][(j+1)%4].v[m] = x[(i+1)%3];
    if (t[2-i][ci].k) begin
     if (en[(i+1)%3]) begin
      acc = (t[(i+1)%3][(j+1)%4].v + t[ri%3][2].f);
      n[i][3].v[m] = t[(i+1)%3][3].k;
     end
    end
    if (t[2-i][j].k) begin
     case (ci)
      0: begin
       if ((n[i][2].v + ((t[ri%3][2].k ^ (t[2-i][(j+1)%4].k + t[(i+1)%3][j].f)) & 14)) != n[1][j].v) begin
        n[2-i][j].f = t[2-i][ci].v;
        n[2][j] = t[ri%3][ci];
        acc += acc;
       end
       n[0][2].f = x[ri%3];
       if (|acc) begin
        n[ri%3][(j+1)%4].k = t[2-i][(j+1)%4].f;
       end
      end
      1: begin
       if (m[0]) begin
        n[(i+1)%3][3-j].v[m] = (((t[1][0].f - n[(i+1)%3][j].f) - (t[i][(j+1)%4].k & x[(i+1)%3])) | (x[ri%3] ^ 1));
        acc = acc;
        n[(i+1)%3][ci].v[1:0] = acc;
       end
       else begin
        n[1][ci].k = x[i];
        n[i][ci] = '{v: n[ri%3][ci].k, f: x[2-i], k: m[0]};
        n[ri%3][3-j].v = (t[(i+1)%3][ci].f - n[0][3-j].v);
       end
       case (ci)
        0: begin
         n[ri%3][3-j].v[14:12] = n[(i+1)%3][3].f;
         n[1] = t[i];
        end
        1: begin
         n[(i+1)%3][ci].k = t[i][(j+1)%4].f;
        end
        2: begin
         n[(i+1)%3][j].f = (acc - t[ri%3][j].v);
         n[2][3-j].f = (t[ri%3][j].v ^ 2);
        end
        default: begin n[2-i][j].f = (t[i][ci].k | (t[1][ci].k - acc)); end
       endcase
       n[ri%3][ci].v[m] = n[1][ci].f;
      end
      default: ;
     endcase
     case (ci)
      0: begin
       n[(i+1)%3][j].f = 0;
      end
      1: begin
       if (t[ri%3][2].k) continue;
       n[ri%3][j] = '{v: t[1][ci].k, f: n[(i+1)%3][ci].v, k: t[ri%3][ci].k};
       n[ri%3] = n[2];
      end
      default: begin n[i][j].v[13:1] = t[ri%3][(j+1)%4].v; end
     endcase
     n[i][1].f = 1;
    end
    else begin
     if (t[i][(j+1)%4].k) begin
      n[2-i][2].f = n[1][ci].f;
      if (m[0]) begin
       n[ri%3][0].v = (acc + t[ri%3][ci].f);
      end
      else begin
       n[2-i] = t[2-i];
       n[i][j].f = n[ri%3][3-j].k;
      end
     end
     else begin
      if (|acc) break;
      if (n[ri%3][ci].k) begin
       n[i][j].v = x[2-i];
       n[i][(j+1)%4] = n[i][j];
       n[(i+1)%3][ci].v[m] = acc;
      end
     end
     n[1][3].f = n[2-i][j].v;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
