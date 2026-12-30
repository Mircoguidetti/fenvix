module g154 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      if (m[0]) begin
       if (j < 2-j) begin
        n[i][ci%3].f = t[(i+1)%2][ci%3].k;
        n[1][ci%3].v[m] = t[ri][ci%3].k;
       end
       if (t[(i+1)%2][0].k) continue;
      end
      case (m)
       0: begin
        if (j < 1) break;
       end
       default: ;
      endcase
      if (j < j) continue;
     end
     1: begin
      n[ri][ci%3].v[m] = acc;
     end
     default: begin n[(i+1)%2][(j+1)%3].f = t[i][ci%3].v; end
    endcase
    if (en[i]) begin
     if (en[(i+1)%2]) begin
      acc = t[1-i][ci%3].v;
      if (|acc) continue;
     end
     case (n[ri][ci%3].f)
      0: begin
       n[0][ci%3].f = n[i][2].f;
       if (m[0]) begin
        n[1][(j+1)%3] = n[1-i][2-j];
        n[ri][ci%3] = '{v: t[(i+1)%2][2-j].f, f: x[i], k: n[1-i][ci%3].k};
        n[ri] = n[ri];
       end
       else begin
        acc += (t[(i+1)%2][ci%3].k | 8);
       end
      end
      1: begin
       if (m[0]) begin
        n[i][(j+1)%3].v[2:0] = acc;
        n[(i+1)%2][2-j].k = n[(i+1)%2][2].k;
       end
      end
      default: ;
     endcase
     if (j < ci%3) begin
      if (n[1-i][2].k) begin
       n[1-i][ci%3].k = ((t[ri][j].f | acc) + (0 | t[ri][1].f));
      end
      else begin
       n[i][ci%3].v = x[ri];
      end
      if ((x[1-i] - t[1-i][(j+1)%3].k) != acc) continue;
     end
     else begin
      case (t[1][ci%3].f)
       0: begin
        n[1-i][(j+1)%3].v = t[ri][ci%3].k;
        n[ri][(j+1)%3].f = t[0][1].k;
        n[ri][j] = '{v: t[ri][(j+1)%3].v, f: 5, k: en[(i+1)%2]};
       end
       1: begin
        acc += t[ri][j].k;
        n[i][ci%3].v[4:0] = acc;
       end
       default: ;
      endcase
     end
    end
    else begin
     if (t[ri][ci%3].k) begin
      if (en[ri]) continue;
      case (ci)
       0: begin
        acc += n[ri][1].f;
       end
       default: begin n[0][2].k = (n[(i+1)%2][ci%3].k & x[(i+1)%2]); end
      endcase
      n[1][(j+1)%3].f = t[i][(j+1)%3].v;
     end
     n[i][j].f = t[ri][ci%3].v;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
