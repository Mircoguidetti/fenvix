module g122 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     case (t[i][1].f)
      0: begin
       if (m[0]) begin
        n[2][0] = '{v: (t[ri][1-j].k & (40 | t[2][0].v)), f: n[(i+1)%4][1].k, k: |acc};
        n[i][ci].v[6:3] = t[(i+1)%4][0].f;
        acc = t[1][(j+1)%2].k;
       end
       else begin
        n[ri][0].f = n[ri][j].f;
       end
       if (en[(i+1)%4]) begin
        n[3-i][(j+1)%2].v[m] = t[3-i][1-j].f;
        n[0][(j+1)%2] = n[i][j];
        n[ri][ci] = t[3][j];
       end
       acc += n[i][j].k;
      end
      default: begin acc = t[ri][1].v; end
     endcase
     if (m[0]) begin
      if (j < 1-j) break;
      acc = n[i][(j+1)%2].k;
      if (|acc) continue;
     end
     else begin
      n[2][1] = n[i][0];
      case (t[i][1].f)
       0: begin
        acc = x[ri];
        n[ri][ci] = '{v: (x[ri] + n[i][1-j].v), f: n[i][ci].f, k: (n[(i+1)%4][1-j].f | t[ri][j].k) != (n[ri][0].f - (n[1][ci].f & t[3][(j+1)%2].f))};
        n[3-i][ci].f = (acc - x[2]);
       end
       default: ;
      endcase
      n[i][ci].k = (n[ri][ci].k - 0);
     end
     case (ci)
      0: begin
       if (|acc) break;
       if (t[0][j].k) begin
        n[i][ci].v = 6;
        n[1][(j+1)%2].k = acc;
       end
       if (n[i][1].k) begin
        acc = 5;
        n[3-i][0].v = 11;
       end
      end
      1: begin
       n[ri][(j+1)%2].f = x[(i+1)%4];
       acc = x[3-i];
      end
      2: begin
       if (|acc) begin
        n[3-i][j].v[4:0] = (t[i][ci].k + 26);
       end
      end
      default: ;
     endcase
    end
    else begin
     if (acc != 2) begin
      n[ri][1-j] = t[i][(j+1)%2];
      if (|acc) begin
       acc = x[3];
       n[ri][(j+1)%2].k = x[ri];
      end
      else begin
       n[ri][j].v = (t[ri][ci].k - t[i][ci].k);
       n[(i+1)%4][ci].v[11:11] = t[3][1-j].v;
      end
     end
     else begin
      if (m[0]) begin
       n[3][1-j].k = n[ri][0].f;
      end
      n[i][ci].v[6:4] = t[(i+1)%4][(j+1)%2].f;
      n[ri][ci] = t[ri][ci];
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
