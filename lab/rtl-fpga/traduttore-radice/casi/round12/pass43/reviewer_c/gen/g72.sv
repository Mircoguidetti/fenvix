module g72 #(parameter R=2, C=4, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci) begin
     n[ri][1].v = n[ri][0].f;
     if (t[ri][3-j].v != 9) break;
     if (j < (j+1)%4) break;
    end
    n[i][j].v = t[ri][ci].f;
    if (i == i) break;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == i) begin
     if (m[0]) begin
      acc = (t[ri][3-j].k ^ 27);
      acc = x[(i+1)%2];
     end
     else begin
      if (|acc) begin
       n[1][3-j] = n[(i+1)%2][3];
       acc = x[1];
       n[ri][ci] = '{v: n[i][j].k, f: t[1-i][ci].f, k: |acc};
      end
      else begin
       n[i][3-j].v = (n[ri][ci].v - t[0][ci].v);
      end
     end
     n[0][ci] = t[ri][3-j];
    end
    else begin
     n[i][ci] = '{v: t[ri][ci].f, f: acc, k: j < ci};
     acc = t[ri][3].f;
     acc = t[(i+1)%2][3].f;
    end
    if (((x[ri] - ((t[ri][ci].f ^ x[1-i]) - t[ri][1].k)) - t[ri][ci].k) == x[(i+1)%2]) begin
     case (n[ri][ci].f)
      0: begin
       if (m[0]) continue;
       acc = (x[ri] ^ x[(i+1)%2]);
       if ((x[ri] ^ (t[1-i][(j+1)%4].f | ((t[(i+1)%2][ci].v & (9 - t[ri][ci].v)) & 11))) >= 12) begin
        n[i][3].v[m] = t[i][(j+1)%4].k;
       end
       else begin
        n[ri][3-j].f = n[i][ci].v;
       end
      end
      1: begin
       n[ri][j].f = t[1][ci].v;
       if (m[0]) begin
        n[i][j].k = (x[ri] & t[i][ci].f);
        acc = (t[1][(j+1)%4].k ^ ((acc ^ x[ri]) ^ n[i][ci].f));
        n[ri][j].v[4:3] = (n[ri][2].f + x[i]);
       end
      end
      2: begin
       case (t[1-i][(j+1)%4].f)
        0: begin
         n[1-i][ci].v[1:0] = (x[ri] ^ n[ri][(j+1)%4].k);
         n[(i+1)%2][ci].v = (7 ^ (29 ^ n[ri][ci].f));
         acc = t[ri][ci].f;
        end
        default: ;
       endcase
       if (acc == n[i][1].v) begin
        n[0][ci].v[6:3] = t[0][j].v;
        n[(i+1)%2][ci].f = acc;
        acc = x[1-i];
       end
       if (|acc) begin
        n[(i+1)%2][(j+1)%4] = n[i][ci];
        n[1-i][0].v[m] = acc;
        acc += t[1-i][(j+1)%4].f;
       end
       else begin
        n[1-i][j] = '{v: (t[ri][3-j].v & t[ri][ci].v), f: t[ri][3-j].f, k: i == i};
        n[0][ci].v[2:1] = (t[0][0].f | (t[ri][j].v ^ t[0][3-j].f));
       end
      end
      default: begin acc = n[1-i][3-j].v; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
