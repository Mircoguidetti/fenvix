module g105 #(parameter R=4, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][2].f = ((7 | ((t[ri][j].v & (1 & (acc ^ ((acc | ((x[ri] - t[ri][2-j].f) & acc)) - t[3][ci%3].v)))) + x[i])) - (t[ri][(j+1)%3].k + n[ri][2-j].k));
    if (m[0]) begin
     if (n[0][0].k) begin
      n[3-i][(j+1)%3].v = (n[3-i][0].k - x[i]);
      if (m[0]) begin
       n[ri][2].v[m] = ((acc & n[ri][2-j].v) + n[i][(j+1)%3].f);
      end
      n[3-i][j] = t[ri][1];
     end
     else begin
      n[3-i][ci%3].v = n[3-i][0].v;
      if (m[0]) continue;
     end
     case (n[ri][2].f)
      0: begin
       acc += x[ri];
       if (t[ri][j].k) begin
        n[ri][0].v[m] = x[3-i];
        n[ri][ci%3].k = 1;
        n[3-i][2-j].v = (t[3][ci%3].k & (n[i][ci%3].k | t[ri][ci%3].f));
       end
      end
      default: begin n[i][j].v[m] = acc; end
     endcase
    end
    else begin
     if (n[(i+1)%4][(j+1)%3].v != acc) continue;
     n[0][j].v[m] = (t[3][2-j].v ^ n[ri][ci%3].v);
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[3-i][2].v = t[ri][ci%3].f;
    n[ri][j] = '{v: (t[(i+1)%4][2-j].k ^ n[(i+1)%4][2].v), f: n[ri][(j+1)%3].f, k: x[i] < 11};
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
