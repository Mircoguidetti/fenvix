module g7 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][1].v[2:0] = n[i][ci].f;
    if (t[2][(j+1)%2].k) begin
     if (en[1]) begin
      if (j < ci) begin
       n[(i+1)%3][j].v[m] = x[ri%3];
       n[ri%3][1-j].f = x[2-i];
       n[(i+1)%3][ci] = '{v: t[2][ci].f, f: (n[(i+1)%3][1].f + (t[2-i][ci].k | x[i])), k: |acc};
      end
      else begin
       n[ri%3][ci] = t[2][ci];
       n[0][(j+1)%2] = t[0][(j+1)%2];
      end
     end
    end
    else begin
     if (|acc) begin
      n[2-i][0].k = t[2][(j+1)%2].f;
      n[(i+1)%3][0].k = n[0][ci].f;
     end
    end
    if (m[0]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
