module g51 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == ri) begin
     acc += n[ri][3-j].f;
     if (n[0][1].k < (((((x[ri] | (13 ^ (t[ri][2].f | t[0][0].f))) - 3) - (t[1-i][ci].k + ((n[ri][(j+1)%4].f - t[(i+1)%2][ci].f) & t[(i+1)%2][3-j].v))) | (acc ^ 2)) - x[ri])) begin
      if (i == 1) begin
       n[(i+1)%2][3] = '{v: (40 & t[ri][3].k), f: x[1], k: j < j};
       n[0][j].f = acc;
      end
      else begin
       n[i][2].v = x[1-i];
      end
      case (t[ri][ci].f)
       0: begin
        n[ri][ci].k = 0;
       end
       default: begin n[ri][(j+1)%4] = '{v: (x[(i+1)%2] | ((x[ri] + n[(i+1)%2][ci].k) - t[0][j].f)), f: 7, k: j < (j+1)%4}; end
      endcase
      n[ri][0].k = (x[(i+1)%2] + t[(i+1)%2][j].f);
     end
     else begin
      n[i][ci] = '{v: acc, f: acc, k: t[ri][0].k == t[i][0].f};
     end
     if (en[1]) begin
      if (|acc) break;
     end
     else begin
      case (t[i][3].f)
       0: begin
        n[ri][3-j].v[13:9] = (((t[ri][(j+1)%4].f & acc) - x[i]) ^ n[1-i][(j+1)%4].f);
       end
       1: begin
        n[ri] = t[i];
        n[(i+1)%2][ci].v = (t[0][ci].f ^ (t[1][ci].v & t[i][3-j].k));
        n[ri][3-j].f = t[ri][3-j].f;
       end
       2: begin
        n[i] = t[ri];
        acc = (38 & (x[(i+1)%2] ^ t[ri][3-j].f));
        n[ri][ci] = n[i][ci];
       end
       default: ;
      endcase
      case (ci)
       0: begin
        n[0][ci].v = (45 - x[0]);
       end
       1: begin
        n[i][ci].f = t[(i+1)%2][ci].f;
        n[1-i][ci].v[m] = t[i][1].f;
        n[ri][ci].v = t[(i+1)%2][j].v;
       end
       default: begin acc += x[(i+1)%2]; end
      endcase
     end
    end
    else begin
     if (|acc) begin
      n[(i+1)%2][ci].v[m] = 1;
      n[ri][ci].v = 1;
      n[i][j].v = 4;
     end
    end
    if (t[1][ci].k) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
