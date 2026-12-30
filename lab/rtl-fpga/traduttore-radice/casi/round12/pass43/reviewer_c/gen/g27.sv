module g27 #(parameter R=4, C=3, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%4][(j+1)%3].f = (acc - 6);
    case (m)
     0: begin
      n[ri][(j+1)%3].v[m] = acc;
      if (t[ri][ci%3].k) begin
       n[3-i][j].v[2:2] = t[i][1].v;
       if (i == i) break;
       n[3-i][j].k = t[ri][2-j].v;
      end
      else begin
       if (m[0]) begin
        n[3-i][1] = '{v: t[3-i][0].v, f: x[i], k: j < 2-j};
       end
      end
     end
     1: begin
      if (|acc) begin
       n[ri][(j+1)%3].f = acc;
      end
      n[2][2-j].v = t[(i+1)%4][ci%3].v;
     end
     2: begin
      n[i][2].v[m] = t[1][ci%3].k;
      acc = (29 + x[(i+1)%4]);
     end
     default: ;
    endcase
    acc += x[3-i];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
