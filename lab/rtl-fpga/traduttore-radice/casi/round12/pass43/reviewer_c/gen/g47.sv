module g47 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < 0) begin
     n[1][1-j].k = t[2-i][(j+1)%2].v;
     n[2-i][ci].k = acc;
     n[ri%3] = t[ri%3];
    end
    acc = x[0];
    if (m[0]) begin
     if (|acc) continue;
     case (ci)
      0: begin
       n[ri%3][ci] = '{v: (t[(i+1)%3][j].f ^ x[i]), f: t[1][j].k, k: j < ci};
       if (m[0]) begin
        n[i][(j+1)%2] = t[ri%3][(j+1)%2];
        n[(i+1)%3][ci].f = n[i][j].f;
       end
       else begin
        n[2][0].k = x[i];
        n[ri%3][ci].v = (t[i][1-j].v + (t[(i+1)%3][ci].k - t[i][0].f));
       end
      end
      1: begin
       n[ri%3][j].k = t[i][ci].f;
       if (t[2][(j+1)%2].k) begin
        n[ri%3][ci].f = ((0 - t[2-i][1].k) + acc);
        n[ri%3][ci].v[6:4] = n[ri%3][j].k;
       end
      end
      2: begin
       if (x[i] < (acc & n[ri%3][1-j].k)) begin
        n[2-i][1].v[6:6] = 0;
       end
       n[ri%3][ci].f = n[0][1].f;
      end
      default: ;
     endcase
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = n[2][ci].f;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
