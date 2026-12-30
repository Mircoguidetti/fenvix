module g155 #(parameter R=4, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) continue;
    if (|acc) begin
     if (|acc) begin
      n[i][ci].k = t[(i+1)%4][ci].v;
      if (en[i]) begin
       n[ri][ci].k = x[i];
       n[(i+1)%4][ci].v[9:8] = (n[3][2].f - t[ri][j].v);
      end
      if (t[ri][j].k) begin
       n[ri][j].f = x[3-i];
      end
      else begin
       n[(i+1)%4][ci] = '{v: t[3-i][ci].f, f: t[ri][(j+1)%4].k, k: j < ci};
      end
     end
    end
    else begin
     if (t[3-i][3-j].k) break;
     if (|acc) begin
      if (i == 3) begin
       n[ri][(j+1)%4] = t[1][(j+1)%4];
       acc = x[3-i];
       n[(i+1)%4][ci].f = t[0][ci].v;
      end
      if (m[0]) begin
       n[i][j].f = x[i];
      end
     end
    end
    n[2][j].v[m] = acc;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (x[i] != t[ri][ci].v) begin
     n[3-i][3-j].f = acc;
     n[i][2].v[m] = (x[ri] | (t[(i+1)%4][3].f | t[ri][ci].f));
     n[3-i][ci].v[6:6] = (0 & 1);
    end
    if (|acc) begin
     n[3-i][ci].v[m] = t[ri][3-j].v;
    end
    case (ci)
     0: begin
      acc = t[ri][ci].k;
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
