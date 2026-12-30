module g114 #(parameter R=2, C=4, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (j < ci) begin
     if (|acc) begin
      n[0][j].k = acc;
      if ((x[ri] | n[ri][ci].k) < ((x[1-i] ^ acc) ^ x[ri])) continue;
     end
     else begin
      n[1-i][(j+1)%4].v = n[1][3-j].v;
      n[(i+1)%2][3-j].k = (n[1-i][3-j].f + x[1-i]);
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
