module g184 #(parameter R=3, C=2, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[ri%3][0].f)
     0: begin
      n[2-i][j].k = n[i][j].k;
     end
     1: begin
      case (m)
       0: begin
        case (t[2][ci].f)
         0: begin
          n[ri%3][j].k = n[ri%3][1-j].v;
          acc = acc;
         end
         1: begin
          n[ri%3][1] = '{v: x[ri%3], f: n[0][(j+1)%2].f, k: acc < 9};
          n[ri%3][(j+1)%2].k = (t[ri%3][j].f ^ n[(i+1)%3][(j+1)%2].v);
          acc = t[i][0].f;
         end
         2: begin
          n[2-i][0].f = t[ri%3][j].f;
         end
         default: begin n[i][ci].v[m] = t[ri%3][(j+1)%2].v; end
        endcase
        n[i][(j+1)%2] = t[2-i][ci];
        n[ri%3][0].v[m] = t[(i+1)%3][(j+1)%2].k;
       end
       1: begin
        if (m[0]) continue;
        n[i][ci] = t[2-i][1];
       end
       default: begin n[1][1-j].v = (t[(i+1)%3][j].f - n[ri%3][0].v); end
      endcase
      n[(i+1)%3][j].f = acc;
     end
     2: begin
      n[i][(j+1)%2].v[m] = acc;
     end
     default: ;
    endcase
    case (m)
     0: begin
      if (n[(i+1)%3][ci].k) begin
       if (n[i][ci].k) continue;
      end
      n[ri%3][1-j].f = t[2][1].k;
     end
     default: ;
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (m[0]) begin
     if (2 == n[2][j].v) begin
      acc += n[(i+1)%3][ci].f;
     end
     else begin
      acc += t[ri%3][1].f;
      if (en[2-i]) begin
       n[i][(j+1)%2].f = t[i][1-j].k;
       n[i][ci] = n[ri%3][(j+1)%2];
       n[1][ci].f = 5;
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
