module g77 #(parameter R=3, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < (j+1)%3) continue;
    if (j < 2-j) begin
     case (m)
      0: begin
       n[ri%3][(j+1)%3].v[m] = n[ri%3][2].v;
       if (j < j) begin
        n[i][2] = '{v: ((acc + t[2-i][j].k) | acc), f: (x[ri%3] | t[i][0].v), k: m[0]};
        n[i][ci%3].k = 0;
        n[i] = n[2-i];
       end
      end
      1: begin
       if (t[i][j].k) begin
        acc = (n[(i+1)%3][(j+1)%3].f + t[2][ci%3].v);
       end
       if (j < ci%3) begin
        n[2-i][1].v = n[i][(j+1)%3].f;
       end
       else begin
        n[i][(j+1)%3].v[1:1] = t[2][ci%3].f;
        n[ri%3][2-j].v = acc;
        n[2][ci%3] = '{v: x[ri%3], f: t[ri%3][ci%3].f, k: (n[2-i][j].v ^ (x[ri%3] - t[i][ci%3].v)) == t[i][ci%3].v};
       end
      end
      default: begin n[i][2-j].v[m] = t[ri%3][j].f; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
