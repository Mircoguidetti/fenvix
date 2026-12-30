module g185 #(parameter R=2, C=2, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[ri][1].k) begin
     n[0][ci] = t[1][ci];
     if ((n[0][1-j].v + 4) == t[1-i][ci].f) begin
      n[(i+1)%2][ci] = n[1-i][1-j];
      if (n[i][1-j].k) continue;
      if (m[0]) continue;
     end
     else begin
      n[i][0].v[m] = x[ri];
     end
     n[(i+1)%2][0].v[2:1] = n[1][0].f;
    end
    n[ri][(j+1)%2].k = acc;
    if (i == i) begin
     n[ri][ci].f = n[1-i][0].k;
     n[i][1-j] = t[1][0];
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (n[ri][1-j].f)
     0: begin
      if (n[1][ci].v == t[1-i][ci].k) begin
       if (t[(i+1)%2][ci].k) continue;
       if (|acc) continue;
       if (m[0]) continue;
      end
     end
     1: begin
      acc = t[i][ci].k;
     end
     default: ;
    endcase
    n[ri][ci].v[3:2] = n[1-i][(j+1)%2].v;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
