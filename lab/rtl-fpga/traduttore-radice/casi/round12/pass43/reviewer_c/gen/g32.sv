module g32 #(parameter R=2, C=2, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (n[ri][j].f)
     0: begin
      n[ri][0].k = acc;
      n[0][1-j].v = n[0][0].k;
     end
     1: begin
      if (j < (j+1)%2) continue;
     end
     2: begin
      acc = x[i];
      if (en[1-i]) begin
       n[1][0].v = (n[(i+1)%2][j].k - n[ri][0].f);
      end
      else begin
       if (x[ri] >= x[(i+1)%2]) begin
        n[ri][ci] = '{v: 44, f: 2, k: j < j};
        n[ri][1-j].f = (x[1-i] | t[ri][(j+1)%2].f);
       end
       if (i == 1) begin
        n[i][ci].k = t[(i+1)%2][0].k;
       end
       else begin
        n[i][ci].v = n[(i+1)%2][j].f;
        n[ri][ci].v = n[i][j].v;
        n[1-i][(j+1)%2].k = (1 + n[i][ci].k);
       end
       case (n[ri][j].f)
        0: begin
         n[(i+1)%2][j].k = n[1][ci].v;
         n[1-i][j].v[m] = x[(i+1)%2];
         acc = 19;
        end
        1: begin
         n[i][ci].k = x[1-i];
        end
        2: begin
         n[1-i][ci].v[1:1] = (t[1-i][ci].k + (t[ri][ci].v & x[ri]));
        end
        default: begin n[ri][1-j].f = 1; end
       endcase
      end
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
