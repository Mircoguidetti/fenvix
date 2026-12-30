module g198 #(parameter R=2, C=4, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[(i+1)%2]) begin
     case (ci)
      0: begin
       if (m[0]) begin
        n[ri][ci] = t[1][j];
       end
       if (n[1-i][j].k < t[ri][1].k) begin
        n[i][(j+1)%4].k = n[0][1].k;
        n[ri][(j+1)%4].k = x[i];
       end
       if (i == 1-i) begin
        n[1-i][0].v[m] = t[1-i][ci].f;
        n[1][3-j].f = (t[1-i][j].k ^ t[ri][3-j].v);
        n[ri][2].v[4:3] = t[ri][ci].v;
       end
       else begin
        n[i][3-j].f = x[(i+1)%2];
        n[(i+1)%2][ci].k = t[1-i][ci].f;
       end
      end
      default: begin n[(i+1)%2][ci].v[4:0] = x[1-i]; end
     endcase
     n[i][3-j].k = t[(i+1)%2][3-j].k;
    end
    else begin
     n[1-i][(j+1)%4].v = t[0][j].f;
     if (m[0]) begin
      n[(i+1)%2] = n[ri];
      case (t[1-i][(j+1)%4].f)
       0: begin
        acc += t[i][ci].k;
       end
       default: begin n[0][3-j] = '{v: x[1-i], f: (n[(i+1)%2][3-j].k - acc), k: |acc}; end
      endcase
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][0].f = t[1][(j+1)%4].v;
    if (en[ri]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
