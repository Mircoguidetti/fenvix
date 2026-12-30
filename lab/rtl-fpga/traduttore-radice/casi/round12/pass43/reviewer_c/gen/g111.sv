module g111 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri]) begin
     if (i == 1) begin
      case (t[1][2-j].f)
       0: begin
        n[0][j].v[5:0] = t[ri][ci%3].v;
       end
       1: begin
        n[ri][1].v[8:8] = t[i][0].k;
       end
       2: begin
        n[1-i][(j+1)%3].v[8:2] = (t[i][ci%3].k ^ t[1-i][0].v);
        n[ri][0].f = t[i][2].v;
        n[1-i][0] = n[i][1];
       end
       default: begin n[0][ci%3].v = t[1-i][ci%3].k; end
      endcase
     end
     else begin
      n[0][ci%3].v[m] = x[ri];
      if (i == ri) begin
       n[ri][ci%3] = t[ri][2-j];
       n[i][j].v[m] = (t[ri][2].k + (t[ri][ci%3].f + (x[(i+1)%2] | x[1-i])));
       n[0][(j+1)%3] = '{v: n[ri][ci%3].f, f: acc, k: |acc};
      end
     end
     if (t[1][ci%3].k != t[(i+1)%2][2].f) begin
      if (i == 1-i) begin
       n[ri][1].k = (1 ^ n[ri][2-j].f);
       n[0][(j+1)%3].v[1:0] = (n[ri][(j+1)%3].k | (x[0] | x[1]));
      end
      else begin
       acc = n[ri][(j+1)%3].v;
       n[(i+1)%2][ci%3] = n[i][ci%3];
       n[0][ci%3].f = x[1];
      end
     end
     else begin
      acc += n[0][(j+1)%3].f;
      n[0][ci%3].f = 4;
     end
    end
    else begin
     n[i][ci%3].v[8:8] = t[i][ci%3].f;
     if (t[(i+1)%2][2-j].k == (x[i] - (n[i][ci%3].v | x[0]))) continue;
     n[ri][1].v = x[ri];
    end
    n[i][2-j].v[7:4] = (acc + acc);
    n[ri][(j+1)%3] = t[ri][ci%3];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
