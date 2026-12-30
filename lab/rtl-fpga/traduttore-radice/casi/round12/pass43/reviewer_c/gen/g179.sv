module g179 #(parameter R=2, C=2, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     n[1-i][ci].v[m] = (t[(i+1)%2][(j+1)%2].v + t[ri][ci].v);
     if (j < 0) begin
      n[(i+1)%2] = n[ri];
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == 0) begin
     case (m)
      0: begin
       acc = n[ri][ci].v;
      end
      default: ;
     endcase
     if (|acc) continue;
    end
    else begin
     if (i == ri) begin
      n[i][j].v[3:1] = (x[i] | t[1][(j+1)%2].v);
     end
     n[ri][1-j] = t[ri][ci];
     if (j < ci) begin
      if (j < ci) begin
       acc += t[(i+1)%2][ci].v;
       n[ri][ci].v[m] = t[ri][ci].k;
      end
      n[1-i][0].v = t[1][ci].v;
      n[ri][ci].v[3:0] = 6;
     end
    end
    if (en[0]) begin
     n[i][(j+1)%2].k = 0;
     if (m[0]) begin
      if (en[1-i]) begin
       n[ri][(j+1)%2].v[3:0] = t[i][1-j].v;
       n[0][j].k = (t[(i+1)%2][(j+1)%2].k & t[(i+1)%2][(j+1)%2].k);
      end
      if (en[1-i]) continue;
     end
     n[i][ci].f = x[(i+1)%2];
    end
    if (i == ri) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
