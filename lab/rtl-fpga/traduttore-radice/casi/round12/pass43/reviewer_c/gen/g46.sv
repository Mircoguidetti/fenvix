module g46 #(parameter R=2, C=3, W=4)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     n[i][ci%3] = '{v: (x[0] | t[0][ci%3].f), f: x[0], k: en[ri]};
    end
    else begin
     n[i][2-j].f = (t[i][(j+1)%3].f - acc);
     if (n[ri][2-j].f == acc) begin
      n[(i+1)%2][j].k = acc;
     end
     else begin
      if (m[0]) begin
       n[(i+1)%2][j] = '{v: t[(i+1)%2][ci%3].f, f: acc, k: |acc};
      end
      else begin
       n[0][2-j] = t[0][j];
       acc += 40;
       n[1][2-j].k = t[ri][2-j].v;
      end
      case (ci)
       0: begin
        acc += (x[i] & (n[i][(j+1)%3].v - t[0][(j+1)%3].f));
        n[ri][2-j].f = 4;
       end
       1: begin
        n[1-i][ci%3].k = (0 | 1);
       end
       2: begin
        acc = t[(i+1)%2][(j+1)%3].k;
        n[i][ci%3] = t[(i+1)%2][2-j];
        n[ri][2-j].v[2:1] = t[(i+1)%2][2-j].f;
       end
       default: ;
      endcase
     end
     acc = (acc & t[1-i][ci%3].v);
    end
    case (ci)
     0: begin
      if (n[(i+1)%2][j].k) begin
       n[1-i][2-j].k = acc;
       if (n[1-i][1].k) continue;
       n[1-i][2] = t[ri][2];
      end
      else begin
       if ((n[1-i][(j+1)%3].v & n[1][ci%3].k) < t[ri][2].f) continue;
       acc += (t[1-i][ci%3].k ^ t[(i+1)%2][(j+1)%3].k);
       if (acc != acc) continue;
      end
      if (j < ci%3) begin
       n[1][2-j].f = x[i];
      end
     end
     default: ;
    endcase
    n[1][ci%3] = t[(i+1)%2][ci%3];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
