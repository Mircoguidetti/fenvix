module g134 #(parameter R=3, C=4, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (n[(i+1)%3][(j+1)%4].f)
     0: begin
      if (t[ri%3][3-j].k) continue;
      case (t[2-i][ci].f)
       0: begin
        n[ri%3][ci].k = (acc - n[(i+1)%3][ci].v);
        n[i][(j+1)%4].k = t[2-i][ci].f;
        case (n[(i+1)%3][3-j].f)
         0: begin
          n[i][ci].v[6:0] = n[ri%3][ci].v;
         end
         1: begin
          n[2-i][ci].f = ((n[1][j].v & t[(i+1)%3][ci].v) ^ x[ri%3]);
          n[i][ci].v[4:4] = x[i];
          n[1] = t[ri%3];
         end
         2: begin
          n[ri%3][ci].v = acc;
          n[i][j].v[4:4] = 0;
         end
         default: ;
        endcase
       end
       1: begin
        n[ri%3][ci].v = t[ri%3][1].v;
        if (m[0]) begin
         n[i][ci] = '{v: n[ri%3][ci].v, f: t[ri%3][1].k, k: en[2-i]};
         n[1][ci] = '{v: 8, f: x[ri%3], k: i == (i+1)%3};
        end
        case (t[2-i][ci].f)
         0: begin
          n[ri%3] = t[ri%3];
         end
         1: begin
          n[2-i][ci].v[1:1] = x[ri%3];
         end
         default: begin n[ri%3][ci].k = x[ri%3]; end
        endcase
       end
       default: begin n[ri%3][3-j].v = t[(i+1)%3][ci].f; end
      endcase
     end
     1: begin
      if (i == (i+1)%3) begin
       n[ri%3][3-j].k = (t[0][(j+1)%4].v | n[2-i][3-j].k);
      end
      else begin
       case (ci)
        0: begin
         acc = 61;
        end
        default: ;
       endcase
      end
     end
     2: begin
      acc += 60;
      n[i][(j+1)%4].v = (acc | n[i][j].k);
     end
     default: begin n[(i+1)%3][ci] = '{v: t[ri%3][3-j].k, f: t[ri%3][3-j].v, k: |acc}; end
    endcase
    case (n[2][ci].f)
     0: begin
      n[ri%3][(j+1)%4].k = (t[ri%3][3-j].v - (x[1] & t[ri%3][3-j].k));
     end
     1: begin
      n[ri%3][j] = '{v: n[ri%3][ci].v, f: n[ri%3][ci].v, k: j < ci};
      acc = (x[ri%3] & n[ri%3][ci].v);
      n[ri%3][3-j] = '{v: acc, f: (x[2-i] | 0), k: t[(i+1)%3][(j+1)%4].f != x[ri%3]};
     end
     default: begin n[2-i][(j+1)%4].v = t[ri%3][3-j].f; end
    endcase
    n[i][j].v = x[ri%3];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
