module g65 #(parameter R=3, C=3, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if ((n[2][(j+1)%3].v | 1) >= t[ri%3][(j+1)%3].k) begin
     n[ri%3][ci%3].v[m] = t[ri%3][j].f;
     case (m)
      0: begin
       acc += x[2];
       if (j < ci%3) begin
        n[2-i][2-j].k = 0;
        n[1][(j+1)%3].v = t[ri%3][ci%3].k;
        n[ri%3][ci%3].v[4:1] = t[2-i][2-j].f;
       end
      end
      1: begin
       if (en[2]) continue;
       if (n[2-i][ci%3].k) begin
        n[(i+1)%3][2-j].k = acc;
       end
       else begin
        n[ri%3][ci%3].k = t[ri%3][2].v;
        n[ri%3][2].k = n[2-i][2-j].v;
       end
       n[2][ci%3].k = x[2-i];
      end
      2: begin
       acc = t[2-i][(j+1)%3].k;
      end
      default: begin n[(i+1)%3][2].v = t[ri%3][ci%3].f; end
     endcase
     if (j < (j+1)%3) continue;
    end
    else begin
     if ((t[ri%3][j].k & n[ri%3][j].k) < 3) begin
      case (m)
       0: begin
        n[ri%3][j].k = t[(i+1)%3][ci%3].f;
        n[ri%3][ci%3].k = x[ri%3];
        n[ri%3][2-j] = '{v: t[ri%3][j].v, f: t[ri%3][2-j].f, k: i == ri%3};
       end
       1: begin
        n[0] = n[2];
        acc += t[i][j].f;
       end
       2: begin
        n[(i+1)%3][(j+1)%3] = n[(i+1)%3][(j+1)%3];
        acc += t[2-i][ci%3].f;
        acc = ((t[1][2-j].f - t[2-i][2-j].v) ^ 28);
       end
       default: ;
      endcase
     end
    end
    case (m)
     0: begin
      n[2-i][ci%3].v[m] = x[2];
      if (t[ri%3][0].k) break;
     end
     default: begin acc = t[ri%3][j].f; end
    endcase
    n[ri%3][(j+1)%3].v[6:5] = (0 & t[ri%3][ci%3].v);
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) break;
    if (|acc) begin
     n[1][1].f = acc;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
