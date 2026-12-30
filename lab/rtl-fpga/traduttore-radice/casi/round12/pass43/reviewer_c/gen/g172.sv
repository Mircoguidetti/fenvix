module g172 #(parameter R=3, C=2, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     if (m[0]) begin
      if (x[0] < (t[2-i][1-j].v + t[ri%3][ci].f)) begin
       n[2-i][j] = t[0][1];
       n[2-i][ci].f = 6;
      end
      else begin
       acc = n[ri%3][ci].v;
      end
     end
    end
    if ((n[i][ci].f - x[2-i]) != t[0][j].f) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
