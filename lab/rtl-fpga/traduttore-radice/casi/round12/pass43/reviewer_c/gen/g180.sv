module g180 #(parameter R=2, C=2, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[(i+1)%2][j].v = (x[1-i] & n[0][ci].v);
    case (m)
     0: begin
      case (m)
       0: begin
        if (m[0]) begin
         n[0][1].f = n[1-i][1-j].k;
         n[ri][1-j].f = (x[i] | 4);
        end
        else begin
         n[i][ci].v[2:1] = x[(i+1)%2];
        end
       end
       default: ;
      endcase
      n[ri][1-j].k = (n[1][1-j].k & (acc ^ (x[ri] | x[0])));
     end
     default: ;
    endcase
    if (m[0]) break;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[i][0].f)
     0: begin
      if (i == 1-i) begin
       n[ri][ci].f = t[ri][1-j].v;
       n[i][1-j] = n[ri][ci];
      end
      else begin
       case (t[ri][j].f)
        0: begin
         n[0][j].k = (t[(i+1)%2][1-j].f | t[1][1].f);
         n[1-i][ci].f = acc;
        end
        1: begin
         n[i][ci] = t[ri][ci];
         acc += x[1-i];
        end
        2: begin
         n[ri][0].v[2:1] = t[i][(j+1)%2].v;
        end
        default: begin n[i][(j+1)%2].k = t[ri][ci].v; end
       endcase
       n[1][ci].k = n[1-i][1-j].f;
      end
     end
     default: begin n[ri][1-j].v[m] = (x[ri] & (1 & (1 | t[1-i][j].v))); end
    endcase
    n[(i+1)%2][j].f = x[ri];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
