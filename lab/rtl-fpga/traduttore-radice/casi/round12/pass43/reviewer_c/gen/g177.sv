module g177 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      if ((((x[ri] + (t[(i+1)%2][2].v + t[0][ci%3].v)) & (n[ri][ci%3].v - t[i][(j+1)%3].f)) | x[1]) == (15 & 10)) begin
       if (t[ri][ci%3].f == acc) begin
        n[ri][ci%3].f = t[1-i][1].f;
        n[1][2-j] = '{v: 60, f: n[1-i][ci%3].k, k: m[0]};
        acc = x[(i+1)%2];
       end
       case (n[(i+1)%2][j].f)
        0: begin
         n[ri][(j+1)%3].k = n[0][0].v;
        end
        1: begin
         n[(i+1)%2][0].v[6:3] = x[1];
        end
        2: begin
         n[(i+1)%2][1].k = t[ri][2-j].f;
        end
        default: ;
       endcase
      end
      else begin
       case (ci)
        0: begin
         n[(i+1)%2][j].f = x[ri];
         n[ri][j].k = 0;
         acc += acc;
        end
        1: begin
         n[0][j] = n[1][j];
         n[0][ci%3].v[m] = (t[1-i][2-j].v + x[(i+1)%2]);
         n[(i+1)%2][j] = t[ri][ci%3];
        end
        2: begin
         n[1-i][2-j].k = t[ri][ci%3].v;
        end
        default: ;
       endcase
      end
      case (t[(i+1)%2][ci%3].f)
       0: begin
        n[(i+1)%2][2].k = x[(i+1)%2];
       end
       1: begin
        n[ri][ci%3] = '{v: (n[i][0].v | 48), f: (t[i][2-j].v + (t[1-i][ci%3].f & (((x[(i+1)%2] | t[ri][2-j].k) & ((acc & t[1-i][j].k) - (t[ri][2].v | acc))) & t[ri][j].f))), k: j < (j+1)%3};
       end
       default: begin acc = acc; end
      endcase
      n[ri] = n[ri];
     end
     default: ;
    endcase
    if (t[ri][2-j].f >= x[(i+1)%2]) break;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if ((t[1-i][ci%3].v - n[i][ci%3].v) == 3) begin
     case (n[(i+1)%2][ci%3].f)
      0: begin
       n[1-i][ci%3].k = n[ri][(j+1)%3].k;
       if (m[0]) begin
        n[ri][ci%3].v[m] = 0;
        acc = t[0][ci%3].k;
       end
       else begin
        n[1-i][ci%3].f = acc;
       end
       acc += (26 | 24);
      end
      default: begin n[ri] = t[ri]; end
     endcase
    end
    else begin
     case (t[(i+1)%2][2-j].f)
      0: begin
       if (j < ci%3) begin
        n[(i+1)%2][0].k = x[i];
        n[ri][j].v[4:0] = (x[1-i] ^ ((x[ri] + 13) & n[1-i][2-j].f));
       end
       else begin
        n[ri][2-j].v[m] = x[0];
        n[i][(j+1)%3] = n[i][ci%3];
        acc = acc;
       end
      end
      1: begin
       case (t[1-i][j].f)
        0: begin
         n[i][j].v[m] = (t[ri][ci%3].v & n[1-i][2].f);
        end
        1: begin
         acc += t[1-i][(j+1)%3].k;
         n[ri][2-j].k = n[ri][1].k;
         n[i] = t[1];
        end
        default: begin n[i][2-j].v[m] = t[(i+1)%2][1].f; end
       endcase
       n[0][j].f = n[(i+1)%2][ci%3].k;
       if (en[(i+1)%2]) begin
        n[ri][2].k = n[0][ci%3].f;
       end
      end
      default: ;
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
