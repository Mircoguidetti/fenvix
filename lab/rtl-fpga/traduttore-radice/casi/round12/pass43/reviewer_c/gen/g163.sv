module g163 #(parameter R=4, C=4, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[3-i] = n[ri];
    if (m[0]) continue;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%4][ci].v[11:10] = acc;
    if (15 != n[ri][ci].k) begin
     if (|acc) begin
      case (m)
       0: begin
        acc += n[3-i][ci].f;
       end
       default: ;
      endcase
      if (j < (j+1)%4) begin
       n[ri][1].v[4:3] = 1;
       acc += (t[ri][ci].k - t[i][ci].k);
      end
      n[3-i][3-j].f = 5;
     end
     else begin
      if (n[ri][1].k) continue;
      if (t[3-i][3-j].v != n[(i+1)%4][ci].k) continue;
      if (j < (j+1)%4) begin
       n[3-i][ci].f = acc;
       n[ri] = t[3-i];
       n[1][1].v = t[2][3-j].v;
      end
     end
     if (m[0]) begin
      n[0][ci].f = (x[ri] & (t[3-i][j].f | t[(i+1)%4][j].k));
      if (en[3-i]) begin
       n[0][(j+1)%4].f = n[3-i][ci].v;
       n[i][1].v = 53;
      end
      if (j < 2) begin
       n[3] = n[0];
       n[3-i][(j+1)%4].v = x[i];
      end
     end
     else begin
      n[(i+1)%4][1].f = n[3-i][j].f;
     end
    end
    else begin
     n[ri][3-j].v[5:2] = x[(i+1)%4];
     n[ri][j].v = t[ri][ci].f;
     n[1][ci].k = x[3-i];
    end
    n[ri] = n[ri];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
