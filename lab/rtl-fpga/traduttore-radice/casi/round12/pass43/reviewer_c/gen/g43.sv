module g43 #(parameter R=2, C=3, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[ri][ci%3].k) begin
     if (i == (i+1)%2) continue;
     case (n[(i+1)%2][(j+1)%3].f)
      0: begin
       case (m)
        0: begin
         acc += x[ri];
         n[i][2] = t[1-i][ci%3];
         n[1-i][ci%3].f = t[ri][j].v;
        end
        default: ;
       endcase
      end
      1: begin
       n[ri][j].k = x[ri];
       n[(i+1)%2][j].f = t[ri][2-j].k;
      end
      default: begin n[i][(j+1)%3].k = t[1-i][ci%3].k; end
     endcase
     if (n[(i+1)%2][ci%3].v < 9) continue;
    end
    else begin
     if (|acc) break;
    end
    n[i][j].v[5:4] = ((x[ri] & t[(i+1)%2][j].v) + 0);
    if (i == 0) begin
     n[1-i][2-j].k = n[(i+1)%2][j].k;
     n[ri][0].v[6:2] = n[0][(j+1)%3].v;
    end
    else begin
     if (m[0]) begin
      if ((acc - x[ri]) != x[(i+1)%2]) continue;
      if (m[0]) continue;
     end
     if (t[ri][j].k) begin
      acc += (t[1][2-j].v | t[1-i][0].f);
      if (i == 1-i) begin
       n[1-i][(j+1)%3].v[5:2] = x[(i+1)%2];
      end
      else begin
       n[ri][ci%3].k = acc;
      end
      if ((n[i][ci%3].k & t[i][ci%3].f) != t[ri][ci%3].k) continue;
     end
     n[i][j] = t[0][j];
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
