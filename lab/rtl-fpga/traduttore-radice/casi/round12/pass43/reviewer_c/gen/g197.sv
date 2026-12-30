module g197 #(parameter R=4, C=2, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == (i+1)%4) begin
     case (ci)
      0: begin
       acc += t[(i+1)%4][ci].f;
       if (t[3-i][1-j].k >= t[i][ci].f) begin
        n[1][(j+1)%2] = '{v: t[ri][j].v, f: t[(i+1)%4][ci].v, k: m[0]};
        acc = 19;
       end
       if (en[ri]) continue;
      end
      1: begin
       if (n[ri][ci].k < n[ri][j].v) begin
        n[1][1-j].f = x[(i+1)%4];
        n[3-i][1-j].v[2:1] = x[ri];
        n[i][(j+1)%2].v = x[(i+1)%4];
       end
       else begin
        n[ri][(j+1)%2].f = n[i][(j+1)%2].f;
        acc += 41;
       end
       n[ri][ci] = t[ri][0];
       n[(i+1)%4][j].k = t[i][0].f;
      end
      2: begin
       if (en[ri]) begin
        n[(i+1)%4][1] = n[(i+1)%4][0];
        n[0][ci].v = t[ri][ci].v;
       end
       else begin
        n[(i+1)%4][0].v[3:2] = t[2][ci].k;
       end
       if (j < ci) begin
        n[2][j] = t[ri][1-j];
        n[(i+1)%4][1-j].v = x[ri];
       end
       else begin
        n[ri][(j+1)%2].f = n[(i+1)%4][ci].v;
        n[i][1] = t[(i+1)%4][ci];
       end
      end
      default: begin n[ri][(j+1)%2].f = t[3-i][1-j].k; end
     endcase
     n[3][1-j].f = t[3-i][ci].v;
     n[i][j].v = t[3][(j+1)%2].f;
    end
    else begin
     acc = t[3][1-j].f;
     if (j < ci) begin
      n[3-i] = n[(i+1)%4];
     end
     else begin
      case (m)
       0: begin
        n[i][ci].k = x[(i+1)%4];
        acc = x[i];
       end
       1: begin
        n[ri][1].v = acc;
       end
       2: begin
        n[i][ci].k = acc;
       end
       default: ;
      endcase
      acc += acc;
      n[0][ci].f = 3;
     end
     n[i][j].f = n[i][1].k;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
