module g167 #(parameter R=2, C=2, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == i) begin
     n[i][(j+1)%2].v = (t[i][1-j].v | 18);
     n[ri][ci].k = t[(i+1)%2][ci].f;
     case (n[ri][0].f)
      0: begin
       n[1][ci].v = t[(i+1)%2][ci].k;
       if (en[ri]) begin
        n[1-i][ci] = '{v: (t[(i+1)%2][(j+1)%2].f | acc), f: ((x[i] | 4) | (acc - t[i][j].f)), k: en[i]};
       end
       else begin
        acc += x[0];
        n[ri][1-j] = '{v: n[i][1].f, f: (t[1][0].f | t[ri][(j+1)%2].k), k: j < ci};
       end
      end
      default: begin n[1-i][1] = '{v: (t[1-i][j].v & 35), f: x[1], k: i == 1}; end
     endcase
    end
    else begin
     acc = 36;
     n[ri][j] = t[0][j];
     case (m)
      0: begin
       n[0][j].k = n[ri][(j+1)%2].v;
       case (m)
        0: begin
         n[1-i][ci].v = acc;
        end
        1: begin
         acc = t[1][ci].v;
         n[(i+1)%2][(j+1)%2] = t[i][1-j];
         acc += n[ri][ci].k;
        end
        default: begin n[0][ci] = '{v: (n[i][1-j].f | acc), f: t[1-i][j].f, k: t[1][ci].k}; end
       endcase
      end
      default: ;
     endcase
    end
    if (en[ri]) begin
     if (m[0]) break;
     n[1-i][ci].v[2:1] = t[(i+1)%2][1].v;
     if (|acc) break;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
