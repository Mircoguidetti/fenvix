module g2 #(parameter R=2, C=2, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[0][ci].k = (x[ri] & ((t[ri][ci].f ^ n[(i+1)%2][ci].v) - t[0][ci].k));
    if (|acc) begin
     case (t[1][0].f)
      0: begin
       if (en[1-i]) begin
        acc = t[1][1-j].k;
        acc = (acc - x[1-i]);
       end
       if ((2 & acc) == (t[1-i][ci].k + acc)) begin
        n[i][ci].v = n[ri][j].f;
       end
       else begin
        n[1-i][(j+1)%2] = '{v: (t[0][(j+1)%2].v ^ (t[1-i][1].k + t[1-i][ci].k)), f: acc, k: i == i};
       end
      end
      1: begin
       if (|acc) begin
        n[ri][1] = '{v: x[1-i], f: t[ri][ci].k, k: t[(i+1)%2][(j+1)%2].k};
       end
       else begin
        acc = n[ri][1-j].f;
        n[(i+1)%2][0].f = t[(i+1)%2][j].k;
        n[(i+1)%2][ci] = '{v: 14, f: t[ri][ci].k, k: |acc};
       end
       if (j < ci) begin
        n[i][1-j].v = x[ri];
        n[1-i][ci] = t[i][(j+1)%2];
        n[0][0] = t[1][ci];
       end
       n[ri][(j+1)%2].f = t[ri][(j+1)%2].k;
      end
      2: begin
       if (t[i][ci].k) begin
        acc += acc;
        n[(i+1)%2][1-j].f = x[ri];
       end
       case (ci)
        0: begin
         n[ri][j] = t[ri][0];
         n[(i+1)%2][1] = '{v: t[1][ci].k, f: t[i][ci].v, k: en[(i+1)%2]};
        end
        1: begin
         n[1-i][0] = t[ri][ci];
        end
        2: begin
         n[1][ci].k = (acc | t[ri][ci].k);
        end
        default: ;
       endcase
      end
      default: ;
     endcase
     n[1-i][0] = t[i][j];
    end
    if (m[0]) begin
     n[1][ci].v[m] = x[ri];
     case (m)
      0: begin
       if (m[0]) break;
       n[i][j].k = (x[ri] & x[0]);
      end
      1: begin
       if (t[ri][ci].f != x[ri]) begin
        n[ri][1-j].v[m] = t[ri][j].f;
        n[1-i][1-j].f = t[0][1-j].f;
        n[ri][1-j].f = t[ri][(j+1)%2].v;
       end
       else begin
        acc = ((x[ri] | acc) & x[1-i]);
       end
       n[1-i][1].v[1:0] = n[i][(j+1)%2].f;
       acc = (x[1] ^ t[(i+1)%2][1-j].v);
      end
      default: ;
     endcase
     n[(i+1)%2][j].f = n[ri][1-j].f;
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == 1) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
