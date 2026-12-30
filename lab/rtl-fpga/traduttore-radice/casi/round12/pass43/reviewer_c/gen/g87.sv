module g87 #(parameter R=2, C=4, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (n[ri][ci].f == t[1-i][ci].v) break;
    if (m[0]) begin
     if (i == ri) continue;
     if (i == ri) break;
     case (ci)
      0: begin
       if (|acc) break;
       case (t[1][j].f)
        0: begin
         n[(i+1)%2][3-j].v = (t[1-i][(j+1)%4].v - n[(i+1)%2][j].f);
         n[(i+1)%2][ci] = t[(i+1)%2][ci];
         n[i][3-j].v[m] = t[(i+1)%2][j].k;
        end
        default: ;
       endcase
      end
      default: ;
     endcase
    end
    else begin
     if (t[1][ci].k) begin
      case (m)
       0: begin
        acc = n[0][3-j].f;
       end
       default: ;
      endcase
      if (|acc) begin
       acc = t[i][1].v;
      end
     end
    end
    n[ri][2].v[m] = n[(i+1)%2][ci].f;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (m[0]) break;
    if (|acc) begin
     n[1-i][ci].v = 3;
    end
    if (m[0]) begin
     if (j < 0) begin
      if (n[i][ci].k == acc) begin
       n[(i+1)%2][ci].v = t[ri][2].k;
       n[(i+1)%2][ci] = n[ri][2];
      end
      else begin
       acc = acc;
       acc += t[(i+1)%2][ci].v;
      end
      case (t[ri][ci].f)
       0: begin
        n[1][ci].f = 7;
        n[i][3-j] = n[i][j];
        n[ri][3-j].f = acc;
       end
       default: begin acc += (x[(i+1)%2] & n[0][3-j].f); end
      endcase
     end
     case (ci)
      0: begin
       if (i == ri) continue;
       acc += t[ri][3-j].f;
       if (i == ri) continue;
      end
      1: begin
       if (j < 0) break;
       if (|acc) continue;
       n[i][(j+1)%4].k = x[i];
      end
      2: begin
       if (en[1-i]) begin
        n[(i+1)%2][ci].v[m] = n[ri][3-j].v;
        n[ri][ci].k = x[(i+1)%2];
        n[i][ci].v = t[ri][ci].f;
       end
       case (n[ri][ci].f)
        0: begin
         n[i][(j+1)%4] = '{v: x[i], f: t[(i+1)%2][(j+1)%4].f, k: (x[(i+1)%2] ^ 11) < t[0][ci].k};
         n[ri][j].f = acc;
        end
        1: begin
         n[(i+1)%2][(j+1)%4] = '{v: n[i][3-j].k, f: n[i][j].f, k: m[0]};
         n[ri][ci].k = n[ri][ci].f;
        end
        default: ;
       endcase
      end
      default: begin n[1-i][(j+1)%4].f = (t[ri][3-j].v ^ 3); end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
