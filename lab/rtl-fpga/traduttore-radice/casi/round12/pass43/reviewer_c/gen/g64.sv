module g64 #(parameter R=3, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     case (ci)
      0: begin
       case (m)
        0: begin
         n[ri%3][j].v[m] = (acc | (t[2-i][ci].v & 0));
         n[(i+1)%3][j].k = n[ri%3][j].k;
         n[ri%3][ci].v = (t[2-i][(j+1)%2].f & t[(i+1)%3][j].v);
        end
        default: begin n[2-i][1].v[13:7] = t[ri%3][j].f; end
       endcase
      end
      1: begin
       if (en[i]) continue;
       n[0][1-j] = n[1][ci];
       n[ri%3][0].v = acc;
      end
      default: begin n[2][1-j].v[5:2] = t[i][0].f; end
     endcase
     if (i == i) continue;
     case (ci)
      0: begin
       n[2-i][(j+1)%2] = '{v: 42, f: t[(i+1)%3][(j+1)%2].v, k: t[1][0].k};
       n[1][1-j].v = t[ri%3][0].v;
      end
      default: begin n[2-i][ci].k = t[ri%3][1-j].k; end
     endcase
    end
    if (i == 1) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
