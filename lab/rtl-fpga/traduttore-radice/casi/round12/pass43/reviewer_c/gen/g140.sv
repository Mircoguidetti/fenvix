module g140 #(parameter R=2, C=2, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) begin
     case (t[i][(j+1)%2].f)
      0: begin
       case (t[1-i][ci].f)
        0: begin
         n[ri][(j+1)%2].v = 13;
         acc += t[i][1].v;
        end
        1: begin
         n[ri] = t[ri];
         n[ri][ci] = t[1][1-j];
         n[ri][0].v[1:1] = n[(i+1)%2][ci].v;
        end
        default: ;
       endcase
       if (t[ri][ci].f != (4 & x[1-i])) begin
        acc += (t[i][1].v - t[ri][ci].v);
        acc += t[(i+1)%2][1-j].f;
       end
       else begin
        n[ri][ci] = n[ri][ci];
       end
       if (|acc) begin
        n[ri][ci] = '{v: t[i][(j+1)%2].k, f: 6, k: j < ci};
        n[1][ci] = t[i][1-j];
       end
       else begin
        n[ri][(j+1)%2].k = t[(i+1)%2][j].v;
        n[(i+1)%2][j].v = acc;
        n[1][(j+1)%2].k = n[1-i][1-j].k;
       end
      end
      default: begin n[ri][ci].f = t[ri][1-j].v; end
     endcase
     if (i == ri) break;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
