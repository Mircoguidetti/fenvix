module g107 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < 3-j) begin
     if (m[0]) begin
      if ((n[ri][(j+1)%4].k & n[(i+1)%2][1].v) >= t[(i+1)%2][ci].f) break;
      if (((t[(i+1)%2][(j+1)%4].f - n[ri][2].f) | acc) != t[0][ci].f) begin
       acc += (acc - t[ri][1].f);
      end
      if (i == 1) begin
       n[1-i][(j+1)%4].v = 0;
       n[(i+1)%2][j].v = ((x[(i+1)%2] | (n[ri][1].v ^ n[1-i][ci].k)) | (t[(i+1)%2][3-j].v & 39));
       acc = t[ri][(j+1)%4].k;
      end
     end
     if (j < ci) break;
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[0][(j+1)%4].v = n[i][ci].k;
    if (m[0]) begin
     acc += t[1-i][ci].k;
     if (i == (i+1)%2) continue;
     n[ri][2].v = t[ri][ci].f;
    end
    else begin
     if (i == ri) begin
      if (j < (j+1)%4) begin
       n[ri] = n[1-i];
       n[1][(j+1)%4].f = x[0];
      end
      else begin
       n[0][ci].v = t[ri][ci].f;
       n[ri][j] = n[(i+1)%2][j];
      end
      n[1][2].v = acc;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
