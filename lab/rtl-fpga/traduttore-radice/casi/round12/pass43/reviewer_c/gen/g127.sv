module g127 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == 1-i) continue;
    if (t[ri][0].v < (acc & (t[1][j].v - n[1-i][3-j].k))) begin
     case (t[ri][(j+1)%4].f)
      0: begin
       case (ci)
        0: begin
         acc += t[0][j].f;
         n[i][j].v[m] = 0;
        end
        default: begin n[i][(j+1)%4].k = 0; end
       endcase
      end
      1: begin
       if (t[i][j].f == (n[1-i][ci].v + 10)) begin
        n[i][j] = n[1-i][0];
        n[1-i][2].k = acc;
       end
       else begin
        n[i][ci].v = t[1-i][1].f;
       end
       n[ri][ci].v[6:5] = t[0][ci].v;
      end
      2: begin
       acc = 54;
      end
      default: begin n[ri][3-j] = t[1-i][3-j]; end
     endcase
     if (j < 3-j) begin
      n[(i+1)%2][0].f = t[(i+1)%2][ci].k;
     end
     else begin
      if (j < ci) continue;
      if (j < (j+1)%4) begin
       n[ri][j] = t[0][2];
       n[ri][ci] = t[1-i][ci];
      end
      if ((t[i][j].v - t[1-i][(j+1)%4].v) == n[ri][ci].k) break;
     end
     if (j < (j+1)%4) begin
      n[ri][3-j] = t[1-i][(j+1)%4];
     end
     else begin
      if (j < (j+1)%4) begin
       n[i][ci] = n[1-i][ci];
       n[1-i][(j+1)%4].v = acc;
      end
      else begin
       n[1-i][ci].f = (n[i][j].k & ((((acc | x[i]) + acc) + t[(i+1)%2][3-j].v) + x[1-i]));
       acc += 0;
       n[i][j].f = (acc | acc);
      end
      n[0][ci].v = (n[1-i][ci].k ^ x[i]);
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
