module g123 #(parameter R=2, C=3, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if ((t[ri][(j+1)%3].f + (acc - t[i][j].v)) == t[ri][2-j].v) begin
     case (t[ri][(j+1)%3].f)
      0: begin
       if (t[ri][ci%3].k != x[1-i]) begin
        n[ri][0] = '{v: 5, f: t[ri][1].k, k: j < j};
        n[i][(j+1)%3].f = x[ri];
        n[ri][(j+1)%3].v[1:1] = n[(i+1)%2][(j+1)%3].f;
       end
       else begin
        acc += t[i][j].f;
        n[i][2-j].f = t[1-i][ci%3].k;
       end
       if (en[i]) begin
        n[ri][ci%3].v = acc;
        n[1][(j+1)%3].k = (x[ri] | n[ri][2-j].k);
        n[1-i][j] = '{v: t[1-i][j].f, f: x[(i+1)%2], k: j < j};
       end
       else begin
        acc = t[i][2-j].v;
        n[i][ci%3].k = n[1][2].k;
        n[1-i][(j+1)%3].k = (0 - 1);
       end
       n[1-i][2-j].v[m] = ((t[(i+1)%2][0].v + (n[1-i][2-j].f + (x[i] | t[0][ci%3].f))) & t[ri][2-j].f);
      end
      1: begin
       if (i == 1-i) continue;
      end
      2: begin
       n[ri][0].k = n[1-i][ci%3].k;
      end
      default: begin n[ri][j].v[2:2] = n[1-i][0].k; end
     endcase
     if (j < 0) begin
      n[ri][(j+1)%3].f = x[(i+1)%2];
      n[ri][ci%3].f = (x[ri] | n[ri][ci%3].f);
      if (n[(i+1)%2][(j+1)%3].v == n[ri][ci%3].v) begin
       acc += t[(i+1)%2][j].f;
      end
     end
    end
    else begin
     n[1][(j+1)%3] = t[0][2-j];
     n[(i+1)%2][0] = '{v: (n[ri][2-j].k & n[ri][2-j].v), f: acc, k: |acc};
    end
    if (i == 0) begin
     if (en[(i+1)%2]) continue;
    end
    else begin
     n[ri][j].v[1:0] = n[ri][2-j].k;
    end
    if (|acc) begin
     case (m)
      0: begin
       n[(i+1)%2][j] = t[i][2-j];
      end
      1: begin
       n[1][2-j] = '{v: t[ri][2-j].v, f: t[ri][j].v, k: i == ri};
      end
      2: begin
       if (t[0][ci%3].k) begin
        n[1][ci%3] = '{v: ((t[ri][(j+1)%3].v ^ n[1-i][j].v) & t[1-i][j].f), f: 1, k: m[0]};
       end
       if (t[1][j].k < (14 | ((n[0][0].k ^ t[i][ci%3].v) & t[i][ci%3].f))) break;
      end
      default: begin n[1-i][ci%3].k = acc; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
