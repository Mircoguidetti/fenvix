module g125 #(parameter R=2, C=2, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < j) begin
     if (i == ri) begin
      case (m)
       0: begin
        n[i][(j+1)%2] = n[0][0];
        n[(i+1)%2][ci].v[6:4] = 3;
       end
       default: ;
      endcase
     end
     else begin
      if (m[0]) begin
       acc = t[0][0].f;
       n[i][ci].f = 6;
      end
      else begin
       n[0][1-j].f = 4;
      end
      case (t[ri][1].f)
       0: begin
        n[1][1-j].v[m] = n[1][(j+1)%2].k;
        n[(i+1)%2][0].v[13:2] = x[i];
       end
       1: begin
        n[ri][ci].v[2:0] = n[ri][ci].k;
        n[i][j].f = t[0][j].v;
        n[ri][(j+1)%2].v = t[(i+1)%2][0].f;
       end
       2: begin
        n[(i+1)%2][j].v = x[ri];
        acc = (n[ri][1].f - n[1-i][ci].v);
       end
       default: begin n[ri][j].v[3:1] = t[(i+1)%2][ci].v; end
      endcase
      if (m[0]) continue;
     end
     n[1][1-j].v = x[ri];
     if (m[0]) begin
      if (m[0]) begin
       n[(i+1)%2][1-j].k = t[(i+1)%2][ci].v;
       acc = t[1-i][(j+1)%2].v;
      end
      else begin
       acc = n[i][(j+1)%2].k;
       acc += (((7 | t[1-i][(j+1)%2].k) - t[0][(j+1)%2].v) + 36);
      end
     end
     else begin
      if (n[1-i][ci].k) break;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
