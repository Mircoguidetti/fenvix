module g40 #(parameter R=3, C=4, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri%3][j] = '{v: 58, f: (t[2-i][(j+1)%4].k - 1), k: i == 2-i};
    case (m)
     0: begin
      if (x[ri%3] == x[i]) begin
       if (j < j) begin
        n[0][j].f = ((t[ri%3][j].f + (2 | t[ri%3][0].k)) | x[(i+1)%3]);
        n[(i+1)%3][3-j] = '{v: (22 & n[(i+1)%3][ci].v), f: t[1][3-j].f, k: j < j};
       end
      end
      if (n[(i+1)%3][j].k) break;
     end
     1: begin
      if (m[0]) begin
       n[ri%3][ci] = '{v: x[ri%3], f: (t[ri%3][3-j].v + t[i][j].k), k: (t[i][ci].v & acc) >= (t[(i+1)%3][j].v | t[ri%3][(j+1)%4].f)};
       if (|acc) begin
        acc += t[(i+1)%3][3].f;
        n[i][ci] = '{v: t[2-i][(j+1)%4].k, f: x[1], k: j < j};
       end
       else begin
        n[ri%3][ci] = '{v: x[i], f: n[i][3-j].f, k: n[2-i][1].k};
        acc = (30 | acc);
        n[ri%3][ci].v[m] = x[(i+1)%3];
       end
      end
      if (|acc) begin
       if (en[i]) begin
        n[(i+1)%3][3-j].k = n[2][1].f;
       end
       else begin
        n[0][2].f = 3;
        n[(i+1)%3][ci].v[m] = n[ri%3][(j+1)%4].f;
       end
       n[1][ci] = '{v: acc, f: x[2-i], k: i == 2-i};
      end
     end
     2: begin
      case (n[ri%3][3-j].f)
       0: begin
        n[i] = n[ri%3];
       end
       1: begin
        if (x[(i+1)%3] >= n[(i+1)%3][(j+1)%4].v) begin
         n[i][ci].f = acc;
         n[ri%3][j].v[m] = (t[ri%3][(j+1)%4].v ^ (t[(i+1)%3][0].v - ((n[(i+1)%3][(j+1)%4].f & (t[(i+1)%3][2].k - (x[2] ^ n[2-i][ci].v))) - n[ri%3][ci].v)));
         n[(i+1)%3][ci].f = 0;
        end
        if (en[ri%3]) begin
         n[ri%3][0].v[m] = t[ri%3][3-j].v;
         n[(i+1)%3][ci].k = 0;
        end
        n[i][ci].v[8:6] = 6;
       end
       default: ;
      endcase
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
