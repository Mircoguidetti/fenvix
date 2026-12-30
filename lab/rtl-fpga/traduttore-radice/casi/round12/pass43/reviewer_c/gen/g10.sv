module g10 #(parameter R=4, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      if (t[ri][1].k) break;
      n[(i+1)%4][ci] = t[1][0];
      if (t[(i+1)%4][(j+1)%2].k) begin
       if (|acc) begin
        n[3][ci].v[10:5] = (t[i][0].v & (10 ^ t[i][0].f));
       end
       else begin
        n[3][ci].f = n[3-i][1-j].k;
       end
       n[(i+1)%4][1-j] = t[(i+1)%4][ci];
      end
     end
     default: begin n[3-i][1].k = t[ri][ci].f; end
    endcase
    if (n[ri][1].k) begin
     if (j < ci) begin
      if (en[i]) begin
       acc = n[3][0].v;
       n[3-i][ci] = '{v: x[ri], f: x[ri], k: en[ri]};
      end
      else begin
       n[i][1-j].v[m] = t[i][ci].v;
      end
      if (|acc) continue;
     end
    end
    else begin
     if (x[3-i] == t[i][1].v) begin
      case (t[3][1-j].f)
       0: begin
        n[1][1] = t[i][j];
       end
       1: begin
        n[(i+1)%4][1].k = t[2][ci].f;
       end
       default: begin n[3][ci] = '{v: x[ri], f: t[ri][ci].v, k: |acc}; end
      endcase
      n[i][ci].f = n[3-i][ci].v;
      case (m)
       0: begin
        acc = (x[i] - t[3-i][(j+1)%2].k);
        n[(i+1)%4][ci] = '{v: (x[i] | n[1][ci].f), f: x[ri], k: en[2]};
        n[3][j].f = 0;
       end
       1: begin
        n[3-i][j].k = n[ri][j].f;
       end
       2: begin
        acc = acc;
        n[(i+1)%4][0] = '{v: (((n[ri][(j+1)%2].v - 50) + n[0][ci].v) & x[3-i]), f: (x[ri] ^ x[ri]), k: en[ri]};
        n[i][ci].v[4:2] = t[i][j].v;
       end
       default: ;
      endcase
     end
     else begin
      if (j < ci) begin
       n[ri][j].k = t[ri][ci].v;
      end
      else begin
       n[ri][1].f = t[3][ci].f;
      end
     end
     n[i][j].v = t[i][1-j].k;
     if (|acc) begin
      case (m)
       0: begin
        n[ri][(j+1)%2].v[m] = t[i][ci].k;
       end
       1: begin
        n[3][ci].v[3:0] = t[3-i][(j+1)%2].v;
        n[1][(j+1)%2].v[m] = x[ri];
        n[(i+1)%4][ci] = '{v: (n[ri][0].f - acc), f: acc, k: m[0]};
       end
       2: begin
        n[3-i][(j+1)%2].k = x[i];
        n[3][(j+1)%2].k = t[ri][ci].k;
        n[ri][(j+1)%2].v = x[ri];
       end
       default: begin n[3][(j+1)%2].v = x[3-i]; end
      endcase
      if (en[3-i]) begin
       n[3-i][j].f = 0;
       n[i][1].v = n[ri][j].v;
       n[ri][j] = '{v: t[(i+1)%4][j].v, f: t[ri][1-j].f, k: j < 0};
      end
      else begin
       n[ri][ci].v[1:1] = 1;
       n[ri][ci].v = x[i];
      end
     end
     else begin
      n[1][j].k = n[3][j].v;
      if (m[0]) begin
       n[(i+1)%4][j].k = acc;
       n[3-i][ci] = '{v: t[2][j].k, f: x[2], k: m[0]};
      end
      else begin
       n[3-i][j].v[m] = (x[ri] ^ t[i][(j+1)%2].f);
       n[0][ci].f = x[(i+1)%4];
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
