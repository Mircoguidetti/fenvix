module g120 #(parameter R=4, C=2, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (n[ri][1-j].f)
     0: begin
      if (t[(i+1)%4][ci].f < t[i][0].v) begin
       if (m[0]) begin
        n[i][j].f = t[(i+1)%4][1].f;
        n[3-i][1-j].f = (t[i][ci].k ^ x[3-i]);
        n[(i+1)%4][j].v[6:2] = n[1][ci].v;
       end
       else begin
        n[ri][(j+1)%2].v[5:2] = n[3-i][ci].f;
        n[1][1-j].f = (0 | x[3-i]);
       end
       case (ci)
        0: begin
         n[ri][ci] = '{v: x[(i+1)%4], f: ((n[ri][(j+1)%2].v + (n[(i+1)%4][ci].f | t[3-i][1-j].f)) | (n[3-i][ci].v & t[3-i][0].k)), k: |acc};
         n[ri] = n[i];
        end
        1: begin
         n[(i+1)%4][1] = t[ri][j];
         acc += (t[(i+1)%4][ci].k ^ n[(i+1)%4][1-j].k);
        end
        2: begin
         n[ri][ci] = '{v: t[ri][0].v, f: n[ri][j].f, k: |acc};
         n[2][ci].k = acc;
         n[ri][(j+1)%2] = '{v: x[ri], f: n[(i+1)%4][(j+1)%2].f, k: i == (i+1)%4};
        end
        default: ;
       endcase
      end
     end
     default: begin n[0] = n[ri]; end
    endcase
    n[3-i][j].f = n[ri][1].k;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][ci].f = n[(i+1)%4][(j+1)%2].f;
    if (t[ri][ci].k) continue;
    if (en[ri]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
