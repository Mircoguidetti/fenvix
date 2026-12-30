module g138 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri][(j+1)%3].v = 62;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[i]) begin
     if ((t[ri][ci%3].f & n[ri][ci%3].k) != (acc - acc)) begin
      if (j < (j+1)%3) begin
       n[i][ci%3] = n[1-i][j];
      end
     end
     else begin
      n[1-i][ci%3].k = (t[ri][2].k & t[1][2-j].k);
     end
     if (j < ci%3) begin
      if (i == 1-i) begin
       n[(i+1)%2][0] = '{v: (n[(i+1)%2][(j+1)%3].k - x[1]), f: t[1][ci%3].f, k: x[ri] != acc};
      end
      else begin
       n[ri][ci%3].f = x[1];
      end
      if (i == i) begin
       n[(i+1)%2][j].f = t[ri][2-j].v;
       n[(i+1)%2][2-j].v[9:3] = t[i][j].k;
       acc += acc;
      end
     end
     else begin
      if (n[ri][2-j].k) begin
       acc = x[i];
       n[0][ci%3].v = t[ri][(j+1)%3].f;
      end
      else begin
       n[1-i] = n[i];
       acc = t[ri][ci%3].f;
      end
      if (en[(i+1)%2]) begin
       n[i][ci%3].v = x[ri];
       n[1-i][ci%3].k = t[1-i][0].f;
       n[1][2-j].k = (n[1][ci%3].k ^ x[0]);
      end
      n[1-i][ci%3] = n[ri][j];
     end
     if (|acc) begin
      if (t[ri][j].k) continue;
      if (i == i) begin
       n[i][j].v[2:2] = n[1-i][j].v;
      end
      else begin
       n[1-i][ci%3].k = x[0];
      end
      case (m)
       0: begin
        n[ri][0].v[11:2] = 55;
        n[i][2-j] = '{v: x[i], f: x[1-i], k: m[0]};
        n[ri][(j+1)%3].k = x[(i+1)%2];
       end
       default: ;
      endcase
     end
    end
    else begin
     if (|acc) continue;
     case (ci)
      0: begin
       if (t[i][2-j].f == t[ri][2].f) begin
        n[i][2-j] = t[i][j];
       end
       else begin
        n[ri][2-j].v[4:0] = t[(i+1)%2][ci%3].k;
        n[1-i][2-j].k = acc;
        n[0][2-j].v[m] = x[ri];
       end
      end
      default: ;
     endcase
     if (j < (j+1)%3) begin
      case (ci)
       0: begin
        n[1-i][ci%3].v = (x[(i+1)%2] | n[1-i][(j+1)%3].f);
        n[i] = t[1-i];
        n[0] = n[i];
       end
       1: begin
        n[1-i][j].v = (43 | n[1][2-j].k);
       end
       2: begin
        n[(i+1)%2][2-j] = t[i][j];
        n[i][2-j].f = 6;
       end
       default: begin n[ri][ci%3].v = 0; end
      endcase
      n[(i+1)%2][(j+1)%3].f = x[0];
     end
     else begin
      case (n[1][ci%3].f)
       0: begin
        n[ri][(j+1)%3] = '{v: t[ri][1].v, f: (x[(i+1)%2] + 6), k: i == i};
        n[i][ci%3].f = acc;
       end
       1: begin
        acc = acc;
       end
       default: ;
      endcase
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
