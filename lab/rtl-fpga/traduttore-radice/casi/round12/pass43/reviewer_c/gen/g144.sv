module g144 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == (i+1)%3) begin
     if (en[i]) begin
      n[2-i][ci].f = n[2-i][ci].k;
      n[i][1] = t[(i+1)%3][ci];
     end
     else begin
      n[ri%3][1-j] = '{v: t[ri%3][ci].k, f: (x[ri%3] | t[1][(j+1)%2].k), k: j < j};
     end
     n[ri%3][ci].f = 1;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
