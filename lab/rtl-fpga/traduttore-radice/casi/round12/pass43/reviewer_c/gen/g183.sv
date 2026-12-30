module g183 #(parameter R=2, C=2, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[i][ci].k) continue;
    if (en[0]) begin
     if (m[0]) begin
      n[1][(j+1)%2] = '{v: (10 | t[ri][0].f), f: (6 ^ n[1-i][ci].f), k: acc < (acc - acc)};
      case (t[i][j].f)
       0: begin
        n[(i+1)%2][1].k = x[ri];
        n[ri][1-j].v = x[ri];
        n[ri][ci].f = t[0][1-j].k;
       end
       1: begin
        n[1-i][1-j] = t[i][0];
       end
       default: ;
      endcase
      n[i][(j+1)%2].k = n[1-i][ci].f;
     end
    end
    case (ci)
     0: begin
      n[0][ci] = '{v: 3, f: t[ri][(j+1)%2].k, k: i == (i+1)%2};
      acc = t[(i+1)%2][1].f;
      n[1-i][0].v[m] = n[ri][1].f;
     end
     1: begin
      acc = 1;
     end
     2: begin
      if (m[0]) begin
       n[i][1-j] = '{v: t[1-i][(j+1)%2].f, f: x[ri], k: m[0]};
       acc += t[ri][1-j].f;
      end
      else begin
       n[(i+1)%2][1].v = 11;
      end
      if (|acc) continue;
      acc = 21;
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
