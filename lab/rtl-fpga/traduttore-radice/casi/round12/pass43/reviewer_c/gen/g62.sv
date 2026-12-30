module g62 #(parameter R=4, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[3-i]) begin
     n[3][1-j].k = 0;
     if (x[ri] != (t[i][1-j].f - t[(i+1)%4][ci].k)) begin
      n[i][(j+1)%2].v[m] = t[3][(j+1)%2].k;
      n[3-i][0].v[m] = x[3-i];
      if (t[i][ci].k) begin
       n[ri][1-j] = '{v: 4, f: (t[0][1].f - t[0][1].v), k: i == ri};
       n[ri][1-j].f = x[i];
       n[3-i][1-j] = n[ri][j];
      end
     end
     if (acc != t[ri][ci].k) break;
    end
    else begin
     if (j < (j+1)%2) begin
      if (t[ri][0].v != (t[ri][ci].k & acc)) continue;
      acc += t[i][1-j].k;
      if (t[i][ci].k) begin
       acc = acc;
       n[3][(j+1)%2].f = x[ri];
       n[2][1-j] = n[3-i][(j+1)%2];
      end
      else begin
       n[3-i][(j+1)%2].k = t[i][(j+1)%2].f;
       n[3-i][ci].k = 0;
      end
     end
     if (j < 1-j) begin
      n[i][ci].v = t[ri][(j+1)%2].f;
      acc = n[ri][ci].f;
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if ((x[ri] + t[ri][(j+1)%2].f) >= t[2][1-j].v) begin
     n[ri][j].f = acc;
     if (i == 3-i) continue;
     n[i][0].v = x[3];
    end
    else begin
     case (m)
      0: begin
       if (t[ri][ci].k) begin
        n[ri][ci].f = x[i];
       end
      end
      default: ;
     endcase
     case (t[1][ci].f)
      0: begin
       n[ri][1] = t[ri][1-j];
       n[(i+1)%4][0].v[1:1] = acc;
      end
      default: ;
     endcase
     if (en[3-i]) continue;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
