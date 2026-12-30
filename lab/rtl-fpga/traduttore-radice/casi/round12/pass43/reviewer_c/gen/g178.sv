module g178 #(parameter R=2, C=4, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc += x[ri];
    if (i == i) begin
     if (m[0]) begin
      n[i][ci].f = ((((n[ri][ci].v - (t[(i+1)%2][ci].k - (x[1-i] ^ t[ri][1].k))) & t[ri][3].v) - 4) | acc);
     end
     else begin
      if (i == (i+1)%2) continue;
      if (j < 3-j) begin
       n[1-i][j].v = t[1-i][0].f;
      end
     end
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc += t[(i+1)%2][(j+1)%4].v;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
