module g176 #(parameter R=2, C=2, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == i) begin
     acc += (x[1] + t[i][1-j].v);
    end
    else begin
     n[1-i][0].v[3:0] = t[0][(j+1)%2].v;
     if (t[ri][ci].f != n[i][1].v) begin
      if (i == 1-i) begin
       n[(i+1)%2][(j+1)%2].f = n[1-i][0].v;
       acc = n[ri][(j+1)%2].v;
       acc += t[1-i][(j+1)%2].k;
      end
      else begin
       n[ri][1-j].v[m] = (t[i][1-j].f | (n[1-i][1-j].v - (n[i][ci].f + (t[ri][(j+1)%2].k ^ t[0][j].f))));
       n[(i+1)%2][ci] = n[ri][1-j];
      end
     end
     case (m)
      0: begin
       case (m)
        0: begin
         n[1-i] = n[ri];
        end
        default: ;
       endcase
      end
      1: begin
       if (t[i][1-j].v == acc) begin
        acc = n[ri][1-j].f;
        n[(i+1)%2][1-j].v = t[0][j].k;
       end
      end
      default: ;
     endcase
    end
    n[i][1-j].k = 1;
    if (j < ci) begin
     if (|acc) break;
     if (i == ri) begin
      if (n[(i+1)%2][1-j].k < t[ri][1-j].k) begin
       n[0][ci].f = t[ri][ci].v;
      end
      case (n[(i+1)%2][j].f)
       0: begin
        n[ri][ci] = '{v: 62, f: x[i], k: i == i};
        n[(i+1)%2][1-j].v[m] = n[ri][ci].f;
       end
       1: begin
        n[1-i][(j+1)%2].k = (t[i][(j+1)%2].k ^ x[ri]);
        n[ri][ci].v = t[(i+1)%2][ci].v;
       end
       default: ;
      endcase
     end
     else begin
      n[ri][ci].v[2:0] = (t[ri][1-j].f - n[i][1].f);
      n[ri][0] = '{v: x[(i+1)%2], f: t[(i+1)%2][(j+1)%2].f, k: m[0]};
     end
     n[ri][1] = n[1][ci];
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[i][ci].k = (x[1-i] | t[ri][(j+1)%2].v);
    if (|acc) break;
    if (en[1]) begin
     n[1][1-j] = n[(i+1)%2][ci];
     if (en[ri]) continue;
    end
    else begin
     if (m[0]) begin
      n[ri][j].v[1:1] = (x[1] ^ t[ri][ci].f);
      case (ci)
       0: begin
        n[1-i][ci].f = n[i][1].k;
        n[(i+1)%2][j] = n[(i+1)%2][1-j];
        n[ri] = n[ri];
       end
       1: begin
        n[ri][1-j].f = t[ri][1-j].k;
        n[(i+1)%2][1-j].f = x[0];
       end
       2: begin
        n[ri][ci].v = x[i];
        n[1-i][0].v[2:0] = x[1];
       end
       default: ;
      endcase
      if (i == ri) continue;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
