module g159 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      if (t[i][0].f != x[i]) begin
       n[(i+1)%3] = n[2-i];
       case (ci)
        0: begin
         n[ri%3][1-j].v = 56;
        end
        1: begin
         acc += acc;
         n[2-i][1-j].v[5:4] = (n[i][ci].f | (n[i][ci].k - (t[ri%3][(j+1)%2].k - acc)));
        end
        2: begin
         n[(i+1)%3] = n[2-i];
         acc += 32;
         acc += x[2-i];
        end
        default: begin n[ri%3][ci].f = t[ri%3][j].f; end
       endcase
       case (ci)
        0: begin
         n[2-i][1-j] = n[ri%3][1-j];
         n[ri%3][ci].v[m] = (t[2][1].v + acc);
         n[(i+1)%3][1-j] = '{v: ((n[2][(j+1)%2].v | t[ri%3][ci].k) & n[1][(j+1)%2].f), f: x[ri%3], k: m[0]};
        end
        1: begin
         n[1][1-j] = n[(i+1)%3][ci];
         acc += (26 | n[(i+1)%3][1].f);
        end
        default: begin n[2-i][j].v = n[ri%3][1].f; end
       endcase
      end
      n[ri%3][ci].v[10:5] = 34;
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
