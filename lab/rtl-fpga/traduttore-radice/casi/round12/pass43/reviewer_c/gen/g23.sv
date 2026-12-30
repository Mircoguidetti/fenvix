module g23 #(parameter R=3, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      n[i][1-j] = n[i][ci];
     end
     default: ;
    endcase
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci) begin
     n[2-i][ci] = '{v: t[ri%3][ci].v, f: t[2-i][ci].k, k: (x[2-i] ^ t[(i+1)%3][ci].v) == (x[(i+1)%3] | (t[(i+1)%3][ci].f + (((x[ri%3] + t[i][1-j].f) | x[2-i]) ^ t[(i+1)%3][1-j].k)))};
     n[0][ci].f = ((6 + 3) - t[ri%3][1-j].f);
     n[ri%3][(j+1)%2] = n[i][ci];
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
