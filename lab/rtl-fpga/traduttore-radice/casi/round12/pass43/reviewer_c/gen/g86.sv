module g86 #(parameter R=2, C=4, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (n[0][j].f)
     0: begin
      n[0][j] = '{v: x[1-i], f: (t[1][ci].f ^ t[1-i][3-j].v), k: |acc};
     end
     default: begin n[ri][(j+1)%4].v[m] = 1; end
    endcase
    if (t[(i+1)%2][0].k) begin
     case (ci)
      0: begin
       if (t[(i+1)%2][ci].k) begin
        acc = x[1-i];
        acc += t[1-i][1].v;
       end
       else begin
        n[i][(j+1)%4].v[2:0] = (t[0][3].f & (4 ^ x[1]));
        n[(i+1)%2][j].f = (x[i] + t[(i+1)%2][(j+1)%4].k);
       end
      end
      1: begin
       n[ri][j].f = x[(i+1)%2];
      end
      default: ;
     endcase
     case (n[0][(j+1)%4].f)
      0: begin
       if (n[(i+1)%2][ci].v != x[0]) begin
        n[1-i][(j+1)%4].v = t[ri][ci].k;
       end
       else begin
        n[i][1].k = t[ri][ci].k;
        n[(i+1)%2][0].k = (((t[(i+1)%2][0].k & n[1][3-j].v) ^ x[ri]) | t[(i+1)%2][j].v);
       end
       n[1-i][1].v[m] = 1;
      end
      1: begin
       if (t[i][0].k) break;
       if (t[1][3-j].k) begin
        n[1][1] = t[1][ci];
        n[1] = n[1-i];
       end
       else begin
        n[i][(j+1)%4] = t[i][3-j];
        n[ri][ci].f = x[0];
       end
       case (t[(i+1)%2][ci].f)
        0: begin
         n[1-i][j].v[m] = (1 - n[ri][ci].k);
         n[ri][j].f = t[(i+1)%2][j].v;
         n[ri][ci].f = t[ri][0].k;
        end
        1: begin
         acc = t[1-i][2].f;
        end
        2: begin
         n[ri][(j+1)%4].v[m] = x[1-i];
         n[0][ci].f = t[i][ci].k;
         acc = t[i][3-j].k;
        end
        default: begin n[(i+1)%2][3-j].k = acc; end
       endcase
      end
      default: begin acc = t[0][0].k; end
     endcase
    end
    else begin
     case (ci)
      0: begin
       if (i == (i+1)%2) continue;
      end
      1: begin
       n[(i+1)%2][ci].v = acc;
       n[ri][(j+1)%4].v = (n[ri][j].v - t[1-i][ci].f);
       n[1-i][j].k = (x[ri] & (t[(i+1)%2][ci].f + t[ri][(j+1)%4].k));
      end
      2: begin
       n[(i+1)%2][ci].k = n[0][2].k;
      end
      default: ;
     endcase
     if (m[0]) begin
      case (ci)
       0: begin
        n[0][j].f = t[1-i][ci].f;
        n[1-i][ci].f = t[(i+1)%2][3-j].v;
        n[ri][(j+1)%4].f = n[ri][ci].v;
       end
       default: ;
      endcase
      if (en[1-i]) continue;
     end
     n[ri][(j+1)%4].v[2:0] = n[0][2].v;
    end
    n[i][ci].k = t[(i+1)%2][ci].f;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
