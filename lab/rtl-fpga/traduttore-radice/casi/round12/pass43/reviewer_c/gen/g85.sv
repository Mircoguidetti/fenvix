module g85 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (t[ri][ci].f)
     0: begin
      if (j < ci) begin
       n[0][ci] = t[1][ci];
       if (en[ri]) continue;
      end
      else begin
       n[i][ci].v[m] = n[i][(j+1)%4].v;
      end
      if (n[1-i][3-j].v == x[(i+1)%2]) continue;
      case (ci)
       0: begin
        acc += t[0][ci].k;
        if (j < (j+1)%4) begin
         n[1-i][(j+1)%4].k = t[(i+1)%2][2].k;
         n[(i+1)%2][ci].f = x[(i+1)%2];
         n[(i+1)%2][ci].f = n[ri][j].k;
        end
        else begin
         acc += t[i][(j+1)%4].v;
        end
        if (en[1-i]) continue;
       end
       1: begin
        n[1-i][j] = n[(i+1)%2][ci];
        if (en[1-i]) continue;
       end
       2: begin
        n[ri][ci] = '{v: t[1-i][ci].v, f: t[1][(j+1)%4].v, k: m[0]};
        if (j < ci) begin
         n[1][(j+1)%4] = t[1-i][3-j];
         n[1-i][3].v = n[i][j].v;
         acc += t[(i+1)%2][(j+1)%4].v;
        end
        else begin
         acc = 2;
         n[ri][ci].f = n[1-i][3-j].f;
         n[(i+1)%2][(j+1)%4] = '{v: 43, f: (n[(i+1)%2][j].f & t[ri][3].v), k: m[0]};
        end
        if (j < 0) begin
         acc += n[1-i][3-j].v;
         acc += (x[i] | acc);
         n[(i+1)%2][ci].f = t[(i+1)%2][2].k;
        end
        else begin
         acc += x[(i+1)%2];
         n[1][3] = '{v: x[(i+1)%2], f: (x[i] ^ 4), k: t[i][3-j].k >= 11};
        end
       end
       default: begin acc += t[ri][(j+1)%4].k; end
      endcase
     end
     default: begin n[1][(j+1)%4] = n[1][j]; end
    endcase
    if (i == ri) begin
     acc += (x[i] ^ ((t[1-i][ci].f & n[1-i][j].v) | t[ri][0].k));
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
