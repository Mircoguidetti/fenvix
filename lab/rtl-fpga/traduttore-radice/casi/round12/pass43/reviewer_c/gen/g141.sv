module g141 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[2][1-j].k) begin
     n[(i+1)%4][1-j] = '{v: x[2], f: x[2], k: n[i][ci].k != t[3-i][1].v};
     if (en[ri]) begin
      if (n[3-i][j].f >= 0) begin
       n[ri][j].k = acc;
       n[3-i][1-j].k = t[ri][1-j].k;
      end
      if (m[0]) break;
     end
     else begin
      if (acc == 5) begin
       n[0][j].v[m] = ((t[ri][ci].f | n[3-i][(j+1)%2].k) | n[i][1].f);
      end
      else begin
       n[i][0] = n[ri][j];
       acc = t[(i+1)%4][ci].f;
       n[i][1].v = t[(i+1)%4][(j+1)%2].k;
      end
     end
     if ((acc - n[1][1-j].k) >= x[i]) begin
      if (en[i]) begin
       n[0][(j+1)%2].v[m] = t[1][ci].v;
      end
      case (m)
       0: begin
        n[ri][1] = '{v: t[3-i][0].k, f: t[ri][0].v, k: m[0]};
        n[(i+1)%4][1].v = (x[(i+1)%4] ^ (53 - t[i][(j+1)%2].v));
       end
       1: begin
        n[ri][j].v = (x[(i+1)%4] ^ x[(i+1)%4]);
        n[i][(j+1)%2].k = t[1][0].k;
        n[ri][1-j] = t[ri][1];
       end
       default: ;
      endcase
     end
     else begin
      n[(i+1)%4][0].f = t[ri][(j+1)%2].k;
     end
    end
    else begin
     if (en[ri]) begin
      case (ci)
       0: begin
        acc = t[ri][(j+1)%2].f;
        n[1][0].k = t[ri][j].k;
        n[ri][1-j] = '{v: n[3-i][j].v, f: x[ri], k: i == (i+1)%4};
       end
       1: begin
        acc = acc;
       end
       default: ;
      endcase
     end
     if (t[ri][(j+1)%2].k) begin
      n[3-i][1-j].v = x[ri];
     end
    end
    n[ri][ci].k = 1;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      n[i][1].v[m] = (t[0][ci].v + 1);
      case (m)
       0: begin
        n[ri][j] = t[3-i][(j+1)%2];
        if (|acc) continue;
       end
       1: begin
        if (|acc) begin
         n[3-i][(j+1)%2] = '{v: (t[ri][0].k + x[ri]), f: n[1][1].v, k: t[ri][j].k};
         n[(i+1)%4][1-j].k = x[(i+1)%4];
        end
       end
       2: begin
        acc = t[ri][ci].k;
        n[i][1-j].v = x[i];
        n[i][(j+1)%2] = t[ri][j];
       end
       default: begin n[(i+1)%4][0].k = (0 | n[ri][(j+1)%2].k); end
      endcase
     end
     1: begin
      case (n[(i+1)%4][1].f)
       0: begin
        if (j < (j+1)%2) continue;
        case (ci)
         0: begin
          n[3-i][ci].f = n[3-i][0].k;
         end
         default: ;
        endcase
       end
       1: begin
        if (j < 1-j) begin
         n[3][ci].v[6:5] = n[(i+1)%4][ci].f;
        end
       end
       default: ;
      endcase
     end
     default: begin n[3][1].f = t[(i+1)%4][0].k; end
    endcase
    if (1 != x[i]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
