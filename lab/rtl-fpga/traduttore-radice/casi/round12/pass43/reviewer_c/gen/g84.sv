module g84 #(parameter R=4, C=3, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (j < 2-j) begin
     acc += (acc - t[ri][(j+1)%3].k);
     n[ri][j].v[1:0] = (n[i][j].k - n[ri][2].k);
     n[ri][ci%3].v[m] = (t[ri][(j+1)%3].v | t[i][0].k);
    end
    if (t[1][ci%3].k) begin
     if (j < 2-j) begin
      if (|acc) begin
       n[ri][ci%3] = '{v: x[ri], f: (((t[ri][ci%3].k & (t[(i+1)%4][2-j].v | n[ri][j].f)) + n[(i+1)%4][1].k) ^ t[ri][j].v), k: i == (i+1)%4};
       n[0][j].f = acc;
      end
      else begin
       n[ri][2-j] = t[ri][ci%3];
      end
      if (|acc) continue;
      if (t[i][2-j].f == t[1][j].v) begin
       n[ri][2-j].k = x[ri];
       n[i][j].v[m] = t[ri][j].v;
      end
     end
     else begin
      if (i == ri) begin
       n[3-i][ci%3].f = (t[ri][ci%3].v & x[2]);
       n[3-i][ci%3].v[3:1] = n[ri][(j+1)%3].k;
      end
      if (m[0]) continue;
      if (t[2][ci%3].k == x[3-i]) continue;
     end
     if (i == i) begin
      if (j < 0) begin
       acc = x[3-i];
       acc += x[3];
      end
      else begin
       n[ri][ci%3].v[m] = n[i][1].k;
       acc = x[0];
       n[ri][(j+1)%3].v = 6;
      end
      if (en[(i+1)%4]) begin
       n[3-i][j].v = n[ri][1].k;
      end
      else begin
       n[ri][j].v[3:2] = acc;
       n[ri][ci%3] = '{v: acc, f: t[(i+1)%4][(j+1)%3].k, k: i == 3-i};
       n[3-i][ci%3].v = (t[ri][j].k - x[1]);
      end
     end
     else begin
      n[3][ci%3] = t[(i+1)%4][j];
     end
    end
    else begin
     n[2][2-j] = '{v: x[(i+1)%4], f: t[(i+1)%4][0].v, k: t[(i+1)%4][(j+1)%3].k};
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     if (j < (j+1)%3) begin
      if (|acc) continue;
      if (i == 0) begin
       n[ri][2-j] = '{v: 7, f: t[i][1].f, k: t[2][ci%3].k};
      end
      else begin
       n[(i+1)%4][(j+1)%3].v = t[i][2].f;
       n[1][0] = '{v: t[1][j].k, f: t[i][1].f, k: m[0]};
       acc = (x[ri] ^ 13);
      end
     end
     if (en[ri]) continue;
    end
    else begin
     if (t[3-i][ci%3].k) continue;
     case (t[i][1].f)
      0: begin
       n[1][2-j] = n[1][j];
       if (n[ri][0].k) continue;
      end
      1: begin
       n[ri][0].f = ((1 & ((x[3] & (x[ri] + (t[3-i][ci%3].v ^ acc))) | x[ri])) ^ acc);
       n[i][2-j] = '{v: n[(i+1)%4][ci%3].v, f: t[(i+1)%4][2-j].v, k: |acc};
      end
      default: ;
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
