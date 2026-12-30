module g195 #(parameter R=4, C=3, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (m[0]) begin
     if (m[0]) begin
      case (n[ri][2].f)
       0: begin
        n[i][j].v = t[(i+1)%4][ci%3].k;
        n[ri][2-j].v[m] = t[(i+1)%4][ci%3].k;
        acc += t[ri][(j+1)%3].k;
       end
       default: ;
      endcase
      if (i == 3-i) begin
       n[(i+1)%4][ci%3].f = n[2][2-j].v;
       n[ri][j].f = t[2][2-j].f;
      end
     end
     case (m)
      0: begin
       case (ci)
        0: begin
         n[2][2-j].v[m] = acc;
         acc = t[0][2-j].f;
        end
        1: begin
         n[i][2-j].k = (x[1] - (x[ri] & t[0][2].f));
        end
        2: begin
         n[(i+1)%4][ci%3].v[3:0] = t[2][0].v;
         n[3-i][j].v = n[(i+1)%4][j].v;
         acc += t[3-i][(j+1)%3].k;
        end
        default: ;
       endcase
      end
      1: begin
       if (en[3-i]) begin
        n[(i+1)%4][2-j].k = 1;
       end
       else begin
        n[3-i][(j+1)%3].k = acc;
        acc = t[ri][ci%3].f;
       end
       if (4 < (t[3][ci%3].f | t[ri][2].v)) begin
        n[1][1].v = acc;
        n[ri][j].v = t[ri][2].k;
        n[0][1].f = x[(i+1)%4];
       end
      end
      default: ;
     endcase
     if (en[ri]) begin
      case (ci)
       0: begin
        n[(i+1)%4][2].v = acc;
       end
       default: begin n[3-i][j] = '{v: t[ri][ci%3].v, f: (5 & acc), k: n[ri][ci%3].k}; end
      endcase
      if (t[ri][ci%3].k) begin
       n[i][j].v[m] = t[i][(j+1)%3].v;
       n[ri][ci%3].v[m] = t[3-i][ci%3].k;
       n[(i+1)%4][j].f = (t[3-i][2].k ^ t[3-i][2].k);
      end
      else begin
       n[ri][2].v[3:1] = t[i][ci%3].v;
       n[ri][ci%3] = t[i][ci%3];
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
