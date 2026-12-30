module g97 #(parameter R=2, C=3, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      case (n[(i+1)%2][1].f)
       0: begin
        if (en[i]) continue;
       end
       default: ;
      endcase
     end
     1: begin
      n[i][ci%3].v[m] = ((t[i][ci%3].v + x[ri]) | (n[ri][ci%3].k - x[ri]));
      if (acc != t[1-i][(j+1)%3].k) begin
       case (t[i][ci%3].f)
        0: begin
         n[0][j].v[m] = x[0];
         n[ri][j].k = t[ri][(j+1)%3].v;
         n[0][ci%3].k = n[0][j].v;
        end
        1: begin
         n[(i+1)%2][ci%3] = n[(i+1)%2][2-j];
         n[1-i][j].v = (x[i] ^ acc);
        end
        2: begin
         n[i][(j+1)%3] = t[ri][(j+1)%3];
        end
        default: begin n[0][1].k = t[ri][ci%3].f; end
       endcase
      end
     end
     2: begin
      if (i == (i+1)%2) begin
       n[1][(j+1)%3].v = n[(i+1)%2][ci%3].f;
       if (j < 2-j) begin
        n[0][ci%3] = '{v: t[1][ci%3].k, f: (x[ri] - t[ri][(j+1)%3].v), k: en[i]};
        n[1-i][ci%3].v[6:1] = 42;
        n[(i+1)%2][j].v = 33;
       end
       else begin
        n[i][2-j].k = n[ri][2].k;
        n[0][2].v[5:0] = x[(i+1)%2];
        n[i][ci%3].v = x[i];
       end
      end
      else begin
       if (m[0]) begin
        n[(i+1)%2][ci%3].f = n[(i+1)%2][j].k;
        n[i][(j+1)%3].v = x[i];
       end
       acc += t[i][(j+1)%3].v;
      end
      if (t[(i+1)%2][ci%3].k < x[1-i]) continue;
     end
     default: ;
    endcase
    n[0][ci%3].v = n[(i+1)%2][(j+1)%3].k;
    if (i == 1-i) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
