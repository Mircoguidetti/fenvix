module g166 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (t[ri][(j+1)%4].f)
     0: begin
      case (ci)
       0: begin
        n[1-i][3-j].v[m] = n[ri][3-j].v;
        if (acc == acc) continue;
        if (j < ci) begin
         n[0][3-j].f = (6 & t[1][j].v);
        end
       end
       1: begin
        n[ri][ci].f = n[ri][1].k;
        if (en[ri]) continue;
        if (i == (i+1)%2) break;
       end
       2: begin
        if (i == (i+1)%2) begin
         acc += acc;
         n[i][(j+1)%4].v[15:12] = t[1][j].v;
        end
        else begin
         acc = acc;
         n[1-i][j].f = acc;
        end
        if (t[ri][3-j].k) begin
         acc += x[1-i];
         n[ri][ci].k = x[(i+1)%2];
        end
        else begin
         n[ri][j].k = x[1];
        end
        if (i == (i+1)%2) begin
         n[i][ci].k = n[1][j].f;
         n[0][3-j].f = t[ri][j].f;
        end
        else begin
         n[0][ci].v[m] = n[ri][3-j].f;
        end
       end
       default: ;
      endcase
      case (m)
       0: begin
        if (|acc) begin
         n[1][j] = '{v: t[1-i][3-j].v, f: ((t[ri][j].k - acc) ^ (t[i][(j+1)%4].f - n[1-i][(j+1)%4].f)), k: n[ri][j].v != (acc & t[i][j].v)};
         n[i][ci] = n[0][j];
        end
        n[1][1].k = (1 & t[1-i][j].v);
       end
       default: ;
      endcase
     end
     default: begin n[0][2] = '{v: x[1-i], f: acc, k: n[ri][(j+1)%4].k}; end
    endcase
    n[0][3-j].k = t[ri][ci].v;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (x[ri] >= t[1][ci].k) begin
     if ((n[i][(j+1)%4].k ^ (0 | t[i][ci].k)) != (acc & acc)) begin
      acc = n[1][j].f;
      if (m[0]) break;
      if (en[ri]) begin
       n[i][(j+1)%4].k = t[1][(j+1)%4].f;
      end
      else begin
       n[1-i][j].f = t[0][ci].f;
       n[0][3] = t[i][ci];
       n[ri][ci] = '{v: x[i], f: t[i][ci].f, k: t[1][(j+1)%4].k};
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
