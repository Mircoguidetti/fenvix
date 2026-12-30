module g59 #(parameter R=2, C=2, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     n[ri] = n[1-i];
     if (|acc) begin
      n[ri][1-j].f = t[1-i][ci].k;
      if (|acc) begin
       n[1-i][ci].v[5:4] = 0;
      end
     end
    end
    else begin
     if (m[0]) begin
      case (t[(i+1)%2][0].f)
       0: begin
        n[(i+1)%2][ci].v = t[ri][ci].v;
       end
       default: begin n[(i+1)%2][j].v[m] = (x[ri] & (x[ri] + (t[0][(j+1)%2].f ^ x[i]))); end
      endcase
      if (t[(i+1)%2][1-j].v >= n[i][j].f) begin
       n[(i+1)%2][j].v = 39;
      end
      else begin
       n[ri][1-j].v[11:10] = x[0];
      end
      if (en[(i+1)%2]) begin
       acc = acc;
       acc += 33;
       n[(i+1)%2][ci] = n[0][0];
      end
     end
     else begin
      if (en[ri]) break;
      case (ci)
       0: begin
        n[i][ci].f = t[0][1-j].k;
       end
       default: begin n[0][ci].v = 31; end
      endcase
      n[0][1-j].k = t[ri][1-j].f;
     end
     if (en[ri]) begin
      n[ri][(j+1)%2].f = t[ri][1-j].k;
     end
     else begin
      if (i == i) begin
       n[1-i][1].f = x[i];
       n[1-i][j] = '{v: t[(i+1)%2][(j+1)%2].k, f: t[1-i][ci].k, k: (n[ri][ci].f - x[(i+1)%2]) < 2};
      end
     end
    end
    acc = acc;
    n[1-i][j].v = t[(i+1)%2][1].f;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][(j+1)%2].v[m] = acc;
    if (2 == t[1][1].f) begin
     case (t[i][ci].f)
      0: begin
       if (n[1][(j+1)%2].f != n[ri][j].v) continue;
      end
      1: begin
       if (en[(i+1)%2]) begin
        acc += t[ri][ci].v;
        acc += t[i][ci].f;
       end
       n[1-i][(j+1)%2].k = t[ri][1].f;
      end
      default: begin n[i][j].v = 23; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
