module g129 #(parameter R=4, C=4, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri]) continue;
    n[ri][(j+1)%4] = t[(i+1)%4][3-j];
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      if (t[3-i][3-j].k) begin
       if (|acc) begin
        n[(i+1)%4][(j+1)%4] = t[3-i][ci];
       end
       n[1][j].v = n[ri][(j+1)%4].f;
      end
     end
     default: begin n[(i+1)%4][(j+1)%4].k = x[2]; end
    endcase
    if (|acc) begin
     n[1][ci].f = t[ri][3].k;
     case (m)
      0: begin
       if (j < ci) begin
        n[ri][ci] = t[3][ci];
        n[3-i][(j+1)%4] = t[(i+1)%4][3-j];
       end
       if (j < ci) begin
        n[ri][j].f = (((n[3][ci].f | t[i][ci].v) + (n[3-i][j].f ^ t[ri][3-j].f)) | t[i][ci].v);
        n[ri][ci].k = acc;
       end
       n[ri][ci].f = t[3-i][j].f;
      end
      default: begin n[ri][j].f = (n[(i+1)%4][ci].k - x[1]); end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
