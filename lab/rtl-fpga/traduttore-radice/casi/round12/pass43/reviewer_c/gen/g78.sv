module g78 #(parameter R=2, C=2, W=8)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (m[0]) begin
     case (n[1][(j+1)%2].f)
      0: begin
       if (m[0]) begin
        n[1-i][(j+1)%2].v = t[ri][ci].f;
        n[ri][ci].k = t[(i+1)%2][j].f;
       end
       else begin
        n[ri][1-j] = t[i][(j+1)%2];
       end
       if (n[0][(j+1)%2].k) begin
        n[ri][1].v[2:0] = t[(i+1)%2][j].v;
       end
       else begin
        n[1-i][ci].v = (x[ri] + acc);
        n[1-i][(j+1)%2].f = t[ri][1].v;
        n[1-i][1].v[2:2] = (t[i][ci].f + x[ri]);
       end
      end
      default: begin n[(i+1)%2][ci].v = acc; end
     endcase
     n[ri][ci].k = x[ri];
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      n[ri][ci] = t[ri][ci];
     end
     1: begin
      if (m[0]) begin
       if (en[1-i]) begin
        n[i][ci] = t[0][ci];
        n[1-i][ci].k = acc;
        n[ri][(j+1)%2].f = n[i][ci].v;
       end
       else begin
        n[1][1].v[m] = (acc - n[1-i][j].k);
       end
       if (x[1] != 9) begin
        n[1][ci] = '{v: (t[i][ci].k + acc), f: t[1][1-j].k, k: i == 1-i};
        n[1-i][1].v[4:0] = t[ri][ci].v;
       end
       n[1-i] = t[1-i];
      end
      else begin
       n[i][0].v[m] = t[ri][(j+1)%2].f;
       if (i == (i+1)%2) begin
        n[(i+1)%2][0].v = t[1-i][ci].k;
       end
       if (m[0]) begin
        n[(i+1)%2][0].k = (t[ri][1-j].k | n[i][1-j].k);
       end
      end
      case (ci)
       0: begin
        case (m)
         0: begin
          acc = acc;
          n[ri][ci].k = (x[i] + n[ri][1].k);
         end
         1: begin
          acc += t[ri][0].f;
          acc += x[(i+1)%2];
          n[1][j].v = t[i][0].v;
         end
         default: ;
        endcase
        if (j < (j+1)%2) begin
         n[ri][0] = '{v: acc, f: (t[1][1-j].f ^ t[1-i][j].v), k: t[i][ci].k >= ((9 + t[0][1-j].k) | (t[ri][ci].v | acc))};
         acc += n[(i+1)%2][j].k;
        end
        else begin
         n[ri][ci].v = 58;
         n[ri][ci].k = acc;
         n[1-i][1].v = ((n[(i+1)%2][1].k ^ x[0]) + (acc | x[(i+1)%2]));
        end
       end
       default: ;
      endcase
      n[ri][ci] = t[ri][(j+1)%2];
     end
     2: begin
      case (t[i][1-j].f)
       0: begin
        if (i == ri) begin
         n[ri][1-j] = t[ri][ci];
        end
        else begin
         n[i][0].v[3:2] = ((t[i][j].f ^ t[i][ci].v) ^ x[ri]);
         n[0][ci].v[3:2] = 2;
        end
       end
       1: begin
        if (m[0]) continue;
        case (ci)
         0: begin
          acc = 29;
          n[1-i][0] = t[i][1-j];
         end
         1: begin
          n[(i+1)%2][0].v[3:1] = t[1][(j+1)%2].k;
          n[ri][(j+1)%2].v[6:2] = t[i][1-j].f;
          acc = t[(i+1)%2][ci].v;
         end
         2: begin
          n[i][0].f = t[ri][j].f;
          n[1-i][(j+1)%2] = t[ri][ci];
          acc += 25;
         end
         default: begin n[1-i][1-j].f = acc; end
        endcase
        if (|acc) continue;
       end
       2: begin
        acc = (t[0][j].k + (acc | t[1-i][j].v));
        if (|acc) continue;
       end
       default: ;
      endcase
      n[(i+1)%2][1-j] = t[1-i][ci];
      if (|acc) begin
       n[1] = t[ri];
      end
     end
     default: ;
    endcase
    if (n[ri][ci].k < 10) begin
     case (t[1-i][0].f)
      0: begin
       if (acc >= n[0][0].v) begin
        n[(i+1)%2][j] = t[ri][1];
        acc += x[1-i];
       end
       else begin
        n[ri][1-j] = t[(i+1)%2][(j+1)%2];
        acc = 55;
        n[0][ci] = t[1-i][j];
       end
      end
      1: begin
       n[i][1-j] = '{v: x[ri], f: x[0], k: t[(i+1)%2][ci].k};
      end
      2: begin
       if (|acc) begin
        n[ri][j] = t[1-i][j];
        acc = x[(i+1)%2];
        n[1-i][0].v[6:6] = t[(i+1)%2][1].f;
       end
       case (n[(i+1)%2][ci].f)
        0: begin
         n[1-i][(j+1)%2].v = x[ri];
         n[1-i][j].v = 15;
         n[i][ci] = n[(i+1)%2][ci];
        end
        1: begin
         n[(i+1)%2][(j+1)%2].v = t[(i+1)%2][(j+1)%2].f;
         acc += n[1][j].f;
        end
        2: begin
         acc = x[ri];
         n[i][(j+1)%2].v = 47;
        end
        default: ;
       endcase
      end
      default: begin n[ri][1-j].f = (7 & acc); end
     endcase
    end
    else begin
     if (j < 1-j) begin
      n[1][(j+1)%2].k = t[i][(j+1)%2].f;
     end
     n[ri] = t[i];
     n[(i+1)%2][(j+1)%2].k = n[(i+1)%2][ci].k;
    end
    n[1-i][(j+1)%2] = t[1][ci];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
