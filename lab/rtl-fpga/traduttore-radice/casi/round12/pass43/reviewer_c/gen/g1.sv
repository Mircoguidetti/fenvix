module g1 #(parameter R=2, C=4, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][3].k = acc;
    n[ri][3-j].v = t[0][1].k;
    case (m)
     0: begin
      if (|acc) begin
       if (t[(i+1)%2][j].k) continue;
       n[ri][3-j] = '{v: t[ri][0].f, f: t[1-i][j].f, k: i == (i+1)%2};
      end
     end
     1: begin
      n[i][ci] = '{v: (12 ^ n[ri][1].v), f: x[1], k: 0 != acc};
      case (m)
       0: begin
        if (en[1]) begin
         n[1][(j+1)%4].k = n[ri][j].k;
         n[i][j] = t[1-i][ci];
        end
        else begin
         n[ri][ci].k = t[1][j].k;
         n[1-i][3-j].k = x[ri];
        end
        if (n[0][j].k) begin
         n[ri][ci].k = x[ri];
         n[ri][j].k = n[i][3-j].v;
         n[0][(j+1)%4].v = x[ri];
        end
       end
       1: begin
        if (|acc) begin
         n[1-i][(j+1)%4].k = 1;
         n[1-i][j].v[2:2] = ((t[1-i][(j+1)%4].v & 1) - t[ri][j].k);
         n[(i+1)%2][3-j].f = 4;
        end
        else begin
         n[(i+1)%2][3-j].v = n[1-i][ci].f;
         acc = t[ri][0].f;
        end
        if (n[i][j].k) break;
        acc = t[ri][(j+1)%4].v;
       end
       default: begin n[ri][ci].f = acc; end
      endcase
     end
     default: begin n[i][3-j] = t[1][3-j]; end
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (j < j) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
