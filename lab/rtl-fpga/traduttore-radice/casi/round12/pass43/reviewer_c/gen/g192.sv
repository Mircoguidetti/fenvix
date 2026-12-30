module g192 #(parameter R=3, C=3, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%3][(j+1)%3].k = n[2-i][ci%3].f;
    n[(i+1)%3][(j+1)%3] = t[(i+1)%3][2-j];
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[2-i][ci%3].k = n[ri%3][ci%3].f;
    if (m[0]) begin
     if (j < ci%3) begin
      n[ri%3][2].k = t[ri%3][j].k;
     end
     n[i][ci%3].v = (acc | n[ri%3][ci%3].k);
    end
    else begin
     if (m[0]) begin
      if (i == 2-i) begin
       n[(i+1)%3][ci%3] = n[ri%3][(j+1)%3];
       n[2-i][ci%3].k = 1;
      end
      else begin
       n[ri%3][1] = n[2-i][2-j];
      end
     end
    end
    n[2-i][2].f = x[i];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
