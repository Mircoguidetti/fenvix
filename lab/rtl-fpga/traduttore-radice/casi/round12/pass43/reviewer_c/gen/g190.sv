module g190 #(parameter R=2, C=2, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = acc;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      if (x[ri] == n[ri][0].k) begin
       if (|acc) break;
       if (i == (i+1)%2) begin
        n[(i+1)%2][j].k = (n[ri][1-j].k - acc);
        n[1][ci] = t[0][1-j];
        n[i][ci].k = t[1-i][ci].f;
       end
       else begin
        n[(i+1)%2][0].f = x[i];
        acc = n[i][ci].k;
        n[ri][(j+1)%2].k = acc;
       end
       n[ri][ci] = '{v: x[1-i], f: (0 & (acc - (acc ^ x[ri]))), k: t[0][ci].k};
      end
      case (t[i][(j+1)%2].f)
       0: begin
        if (en[0]) begin
         acc = (x[ri] | x[ri]);
         n[ri][1-j] = '{v: (t[i][ci].k - acc), f: 6, k: j < 1-j};
        end
        if (t[(i+1)%2][ci].k) begin
         acc += t[ri][ci].f;
         n[ri][1-j].v = (x[(i+1)%2] ^ x[1-i]);
        end
       end
       1: begin
        n[(i+1)%2][(j+1)%2] = t[(i+1)%2][ci];
       end
       2: begin
        n[ri][1-j] = t[ri][j];
        n[ri][(j+1)%2] = '{v: t[ri][ci].f, f: ((x[0] + 2) | x[1]), k: en[ri]};
        if (3 >= 9) continue;
       end
       default: begin n[i][0].v = x[ri]; end
      endcase
     end
     1: begin
      case (m)
       0: begin
        if (m[0]) begin
         n[i][ci] = n[ri][ci];
        end
        else begin
         n[(i+1)%2][1-j].f = acc;
         acc += 3;
         n[ri][ci].f = (t[0][0].k - n[i][1-j].k);
        end
        if (j < (j+1)%2) begin
         n[ri][0].v[5:1] = t[ri][ci].f;
        end
       end
       1: begin
        case (m)
         0: begin
          n[i][(j+1)%2].k = (acc + t[i][1].k);
          n[ri][0].f = n[i][(j+1)%2].f;
         end
         default: ;
        endcase
        n[0][j].v[5:1] = (t[1-i][1].v | ((acc - (acc & n[(i+1)%2][(j+1)%2].f)) ^ acc));
        n[i][0] = '{v: n[1][ci].f, f: t[1][j].f, k: m[0]};
       end
       2: begin
        n[ri][0].v[m] = (acc + t[1-i][j].k);
        n[0][1-j] = t[1-i][0];
       end
       default: begin n[1-i][j].f = (t[ri][1-j].k + n[ri][1-j].f); end
      endcase
      acc += t[(i+1)%2][1-j].k;
      if (|acc) break;
     end
     default: ;
    endcase
    if (i == i) begin
     n[ri][1] = t[ri][1];
    end
    else begin
     case (t[ri][j].f)
      0: begin
       if (i == 0) continue;
       acc = n[0][(j+1)%2].v;
      end
      1: begin
       if (en[1]) begin
        n[i][1] = t[ri][1-j];
       end
       else begin
        n[ri][j].v[2:0] = t[ri][(j+1)%2].v;
       end
      end
      2: begin
       n[ri][ci].v[6:5] = t[ri][1-j].v;
       if (i == ri) begin
        acc += x[ri];
        n[1][j].f = (n[(i+1)%2][1-j].f ^ n[1-i][0].v);
        n[i][0] = '{v: t[ri][ci].f, f: n[ri][1-j].f, k: m[0]};
       end
       else begin
        n[1-i][ci] = '{v: (t[1][(j+1)%2].k | (x[i] - 25)), f: (x[i] - x[ri]), k: |acc};
       end
       n[1][j].v[2:2] = acc;
      end
      default: begin n[i][j].f = t[ri][ci].f; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
