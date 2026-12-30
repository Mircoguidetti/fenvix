module g149 #(parameter R=2, C=2, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == i) begin
     case (m)
      0: begin
       if (i == 1-i) begin
        n[i][ci].v[4:1] = t[ri][(j+1)%2].v;
        n[ri][1-j] = n[(i+1)%2][j];
       end
      end
      default: ;
     endcase
     if (t[ri][(j+1)%2].k) continue;
    end
    else begin
     case (t[i][ci].f)
      0: begin
       n[ri][j] = '{v: x[1-i], f: t[1-i][0].k, k: en[1-i]};
      end
      default: ;
     endcase
     n[(i+1)%2][j].f = x[(i+1)%2];
     n[ri][1-j].v[m] = t[ri][0].v;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
