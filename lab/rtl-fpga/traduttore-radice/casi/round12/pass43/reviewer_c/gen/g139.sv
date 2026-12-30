module g139 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (acc >= x[ri]) break;
    case (ci)
     0: begin
      if (|acc) begin
       if (n[ri][j].k) begin
        n[(i+1)%2][ci] = '{v: t[1][ci].f, f: x[1-i], k: j < ci};
        n[1-i][j].k = (x[0] ^ t[i][1].k);
        n[1][3-j].f = acc;
       end
       acc += (n[1-i][(j+1)%4].k + t[1-i][j].v);
      end
      else begin
       if (|acc) begin
        n[ri][3] = t[i][ci];
        acc = acc;
       end
       else begin
        n[ri][j] = '{v: t[(i+1)%2][ci].f, f: x[ri], k: |acc};
        acc += (x[i] ^ acc);
        n[ri][(j+1)%4] = n[ri][ci];
       end
       acc += t[1-i][3-j].v;
       n[ri][3-j].f = x[ri];
      end
     end
     1: begin
      n[(i+1)%2][j] = n[1-i][j];
      if (|acc) begin
       n[(i+1)%2][ci].k = ((t[i][j].v & t[i][ci].k) | ((acc + t[1-i][ci].k) - acc));
       n[1][ci].f = t[0][3-j].k;
      end
      else begin
       if (n[ri][j].v >= (x[0] + t[ri][3-j].v)) begin
        acc = (t[ri][3-j].k | t[(i+1)%2][ci].v);
        n[ri][3-j].v = t[(i+1)%2][0].k;
        n[(i+1)%2][ci] = t[ri][j];
       end
       else begin
        n[i][2].v[9:4] = (x[ri] ^ 29);
        acc += t[1-i][ci].v;
        n[ri][j].f = acc;
       end
      end
     end
     2: begin
      if (m[0]) begin
       n[i][ci].f = t[1-i][2].v;
      end
      n[i][j].f = x[i];
      n[1-i][ci].f = t[0][j].k;
     end
     default: ;
    endcase
    n[i][3-j].f = t[ri][(j+1)%4].v;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[(i+1)%2][ci].f = (acc ^ n[0][j].v);
    n[ri][0] = t[i][j];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
