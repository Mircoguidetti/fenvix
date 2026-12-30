module g136 #(parameter R=4, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%4][ci%3] = t[(i+1)%4][ci%3];
    case (m)
     0: begin
      n[ri][(j+1)%3] = '{v: 41, f: x[3-i], k: t[ri][2].v < acc};
      case (m)
       0: begin
        if (j < ci%3) begin
         n[(i+1)%4][(j+1)%3].v[12:10] = t[ri][0].f;
        end
        n[3][(j+1)%3].v = x[3];
       end
       1: begin
        n[ri][2-j] = '{v: ((x[ri] & x[i]) | (57 ^ (t[3][2-j].v + (t[2][ci%3].v + (x[i] + (t[ri][2].f | n[ri][j].k)))))), f: acc, k: |acc};
        if (i == ri) begin
         n[ri][2-j].k = n[ri][2].f;
         n[3][1].f = n[(i+1)%4][2].v;
         acc = n[i][ci%3].k;
        end
        if (|acc) continue;
       end
       2: begin
        n[ri][1] = '{v: n[i][0].v, f: acc, k: j < 1};
       end
       default: ;
      endcase
      if (i == ri) continue;
     end
     default: begin n[3-i][(j+1)%3] = '{v: (t[0][ci%3].k ^ ((((n[3-i][ci%3].f & t[3-i][ci%3].v) ^ n[3-i][2].k) - t[(i+1)%4][ci%3].k) & (((n[i][ci%3].v ^ x[(i+1)%4]) + t[0][j].v) - x[ri]))), f: t[ri][0].v, k: 4 >= t[i][(j+1)%3].v}; end
    endcase
    if (i == ri) begin
     if (t[(i+1)%4][0].f != 11) begin
      case (ci)
       0: begin
        n[3-i][(j+1)%3] = t[3-i][j];
        acc = t[ri][2-j].f;
        acc = x[i];
       end
       1: begin
        n[ri][ci%3].v = acc;
       end
       default: ;
      endcase
     end
     else begin
      acc = t[ri][0].k;
      case (m)
       0: begin
        acc = t[0][ci%3].v;
        n[3-i][2-j] = '{v: x[ri], f: 5, k: en[0]};
        n[i][2-j] = t[3-i][ci%3];
       end
       default: begin n[ri] = t[(i+1)%4]; end
      endcase
      n[(i+1)%4][0].k = x[ri];
     end
     if (m[0]) begin
      n[ri][ci%3] = '{v: t[i][2-j].f, f: 4, k: n[i][2].k};
     end
     if (n[i][ci%3].k) begin
      case (n[2][ci%3].f)
       0: begin
        n[ri] = t[i];
        acc += n[ri][(j+1)%3].k;
       end
       1: begin
        n[(i+1)%4][(j+1)%3].k = t[ri][2].f;
        n[ri][1].f = n[ri][(j+1)%3].k;
        n[i] = n[ri];
       end
       default: begin n[1][(j+1)%3] = t[(i+1)%4][2-j]; end
      endcase
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
