module g22 #(parameter R=2, C=2, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (acc < t[ri][ci].v) begin
     if (t[1-i][(j+1)%2].k) begin
      case (ci)
       0: begin
        n[1-i][ci].k = t[0][ci].v;
       end
       1: begin
        n[1-i][1].k = t[ri][j].k;
        n[0][j].v = x[i];
       end
       default: ;
      endcase
     end
    end
    n[(i+1)%2][j] = n[i][0];
    if (en[ri]) begin
     case (t[ri][j].f)
      0: begin
       n[1-i][(j+1)%2].v[3:3] = 0;
      end
      1: begin
       n[(i+1)%2][1].v = n[ri][0].f;
      end
      default: begin n[i][0] = '{v: (6 ^ acc), f: 0, k: |acc}; end
     endcase
     if (en[i]) begin
      if (m[0]) continue;
      acc = n[ri][1-j].f;
     end
     n[ri][0] = t[(i+1)%2][1-j];
    end
    else begin
     n[(i+1)%2][1-j].k = t[1-i][ci].f;
     if (en[0]) begin
      acc = t[(i+1)%2][ci].v;
      if (|acc) begin
       n[ri][j].v = (2 + x[1-i]);
      end
     end
     if (i == 1-i) continue;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
