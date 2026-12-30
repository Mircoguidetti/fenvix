module g21 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][ci%3].v[7:1] = n[0][2].v;
    if (t[ri][ci%3].k) begin
     n[i][0] = '{v: t[1][(j+1)%3].k, f: 7, k: |acc};
     case (n[(i+1)%2][ci%3].f)
      0: begin
       n[(i+1)%2][(j+1)%3].v[9:6] = t[1-i][1].f;
      end
      1: begin
       n[i][j].k = x[ri];
       if (j < j) begin
        n[1-i][2-j] = n[(i+1)%2][(j+1)%3];
       end
      end
      2: begin
       n[0][ci%3].k = t[ri][(j+1)%3].f;
       n[ri][j].f = t[i][(j+1)%3].f;
      end
      default: ;
     endcase
    end
    else begin
     if (m[0]) begin
      n[(i+1)%2][ci%3].f = x[1-i];
      n[ri][0].v[m] = 0;
     end
     else begin
      if (|acc) begin
       n[(i+1)%2][j] = t[(i+1)%2][ci%3];
       n[ri][(j+1)%3].f = x[1];
       n[(i+1)%2][0].v = acc;
      end
      n[i][1] = n[ri][ci%3];
     end
     acc += t[ri][2].f;
     if (t[ri][ci%3].k) break;
    end
    if (t[i][2-j].k == t[i][ci%3].f) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
