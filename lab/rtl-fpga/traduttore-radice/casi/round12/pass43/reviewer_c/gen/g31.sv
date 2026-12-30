module g31 #(parameter R=2, C=3, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) begin
     n[(i+1)%2][ci%3] = '{v: acc, f: x[ri], k: n[0][(j+1)%3].k};
    end
    else begin
     acc += x[i];
     case (m)
      0: begin
       if (i == (i+1)%2) begin
        n[0][2-j].f = t[ri][2-j].k;
        acc += 37;
       end
       else begin
        n[ri][ci%3] = '{v: t[i][(j+1)%3].f, f: (t[1-i][ci%3].v + (t[0][0].v - acc)), k: ((x[i] | t[i][1].k) | n[ri][1].v) == (t[ri][(j+1)%3].k & 14)};
       end
       if (j < ci%3) begin
        n[1-i][2].v[2:0] = t[1-i][2].k;
        n[ri][(j+1)%3].v = n[ri][ci%3].f;
        acc = x[1-i];
       end
       if (m[0]) begin
        n[1][(j+1)%3].v = t[i][j].f;
        acc = t[i][(j+1)%3].v;
       end
       else begin
        acc += t[1][(j+1)%3].v;
        acc = acc;
       end
      end
      default: begin acc = x[1-i]; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
