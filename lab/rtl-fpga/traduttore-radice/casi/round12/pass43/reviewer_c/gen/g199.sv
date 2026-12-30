module g199 #(parameter R=3, C=4, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[2][ci].k != x[0]) begin
     if (|acc) begin
      n[2-i][3-j].v = t[2-i][j].v;
      if (m[0]) continue;
      case (ci)
       0: begin
        n[ri%3][ci].v = (t[ri%3][0].v + t[ri%3][3-j].k);
        n[1][0].v = (t[2-i][ci].k & (acc & 27));
        n[(i+1)%3][j].f = t[2-i][ci].v;
       end
       default: begin n[ri%3][ci].k = (n[2-i][ci].f ^ 0); end
      endcase
     end
     else begin
      case (n[ri%3][ci].f)
       0: begin
        acc = t[ri%3][j].k;
        n[2-i][j].v = n[ri%3][3-j].v;
       end
       default: begin n[1][3-j].v[2:0] = t[i][3-j].f; end
      endcase
      if (j < ci) begin
       n[2-i][ci] = '{v: (acc | (t[2-i][(j+1)%4].k + x[i])), f: t[1][j].f, k: n[(i+1)%3][ci].k};
      end
      else begin
       n[(i+1)%3][ci] = t[ri%3][ci];
      end
      n[ri%3][ci].f = ((t[2-i][j].v + t[2-i][(j+1)%4].f) & x[2]);
     end
    end
    else begin
     n[i][2].v = t[ri%3][ci].f;
    end
    case (ci)
     0: begin
      n[(i+1)%3][0] = n[0][j];
     end
     default: begin n[0][(j+1)%4].v[m] = (x[ri%3] - x[i]); end
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
