module g48 #(parameter R=4, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (n[ri][0].f)
     0: begin
      case (m)
       0: begin
        n[i][ci%3] = t[ri][j];
       end
       1: begin
        n[ri][2-j] = t[(i+1)%4][0];
       end
       default: ;
      endcase
     end
     default: ;
    endcase
    case (t[3][j].f)
     0: begin
      if (i == (i+1)%4) begin
       n[ri][(j+1)%3].v[m] = t[ri][ci%3].v;
       if (i == ri) continue;
      end
      if (j < j) continue;
      n[ri][2-j].f = (7 - (t[0][(j+1)%3].f + ((3 ^ t[i][ci%3].f) + acc)));
     end
     1: begin
      if (t[1][j].k) begin
       n[(i+1)%4][j].v = n[ri][2].f;
       case (n[0][j].f)
        0: begin
         n[ri] = t[2];
         n[2][(j+1)%3].v = 53;
         n[i][0].v = n[ri][ci%3].f;
        end
        1: begin
         n[ri][(j+1)%3] = t[i][(j+1)%3];
        end
        default: begin n[i][j].v = n[i][0].v; end
       endcase
       if (en[i]) begin
        n[1][2-j] = t[ri][2-j];
        n[2][ci%3].k = x[3-i];
        n[(i+1)%4] = n[2];
       end
      end
      else begin
       if (i == ri) begin
        n[2][0].v[1:1] = x[i];
        acc = (((22 - ((t[i][2-j].v | (t[(i+1)%4][ci%3].f ^ n[i][(j+1)%3].f)) - 59)) & x[ri]) | acc);
        n[3][ci%3].v[2:1] = n[(i+1)%4][j].f;
       end
       else begin
        n[3-i][(j+1)%3].v[2:1] = n[i][(j+1)%3].k;
        acc = t[1][ci%3].f;
       end
       acc = t[ri][1].k;
      end
      n[ri][ci%3].f = x[ri];
     end
     2: begin
      if (|acc) begin
       n[ri][2-j].v = (n[ri][ci%3].k - 57);
      end
      if (n[3-i][2-j].k) continue;
      if (i == i) continue;
     end
     default: ;
    endcase
    if (|acc) begin
     n[1][1] = t[ri][ci%3];
     if (m[0]) begin
      if (i == ri) continue;
     end
     if (t[1][2-j].k < x[ri]) begin
      if (m[0]) begin
       n[(i+1)%4][ci%3].k = acc;
       n[2][ci%3] = t[ri][2-j];
       n[1][ci%3].v = t[3-i][j].f;
      end
      case (ci)
       0: begin
        n[(i+1)%4][0].k = n[ri][ci%3].v;
       end
       default: begin acc += 56; end
      endcase
     end
     else begin
      if (|acc) begin
       n[(i+1)%4][ci%3].f = ((t[i][0].f | 5) | t[ri][1].k);
       n[1][j].v[1:1] = acc;
      end
      case (m)
       0: begin
        n[ri][ci%3].v[3:3] = (0 ^ (acc | n[3][(j+1)%3].v));
       end
       default: ;
      endcase
      if (t[(i+1)%4][1].k) begin
       n[(i+1)%4] = n[i];
       n[ri][j] = n[ri][2-j];
      end
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      acc = x[(i+1)%4];
      n[(i+1)%4][j] = '{v: 28, f: (x[3-i] + n[1][2-j].v), k: j < 2};
     end
     1: begin
      case (m)
       0: begin
        if (|acc) begin
         n[ri][(j+1)%3] = t[ri][j];
         n[ri][j].k = t[3-i][j].k;
        end
        else begin
         n[ri][ci%3].v[2:2] = t[i][j].v;
        end
        if (|acc) begin
         n[3-i][0] = '{v: (n[ri][(j+1)%3].k | acc), f: n[ri][0].v, k: t[(i+1)%4][2].k};
         n[3-i] = n[(i+1)%4];
        end
        acc += n[3-i][j].v;
       end
       1: begin
        n[3-i] = t[3-i];
        if (i == i) break;
        if (j < ci%3) continue;
       end
       2: begin
        if (i == ri) continue;
        case (m)
         0: begin
          n[1][ci%3].v[4:3] = t[ri][ci%3].f;
         end
         1: begin
          n[0][ci%3].k = acc;
          n[(i+1)%4][j].k = n[0][2-j].f;
         end
         default: begin n[0][2-j].k = x[(i+1)%4]; end
        endcase
        n[ri][ci%3] = t[3-i][2-j];
       end
       default: ;
      endcase
     end
     default: begin n[3-i][ci%3].f = (t[i][j].k - acc); end
    endcase
    if (i == i) begin
     n[ri] = t[3-i];
     case (n[ri][(j+1)%3].f)
      0: begin
       n[3-i][j].v[m] = t[ri][j].k;
       n[(i+1)%4][j].v[5:4] = t[3-i][j].f;
      end
      1: begin
       if (t[0][(j+1)%3].k) continue;
       n[ri][2].f = x[3-i];
       if (m[0]) begin
        acc = (t[i][2-j].k | x[3-i]);
       end
       else begin
        n[3-i][j].f = t[(i+1)%4][j].v;
        n[ri][2-j].v[m] = acc;
        acc += x[(i+1)%4];
       end
      end
      default: begin acc += acc; end
     endcase
    end
    else begin
     case (t[(i+1)%4][ci%3].f)
      0: begin
       if (|acc) begin
        n[1][(j+1)%3].k = n[(i+1)%4][2-j].f;
        n[i][ci%3] = '{v: x[(i+1)%4], f: 4, k: en[i]};
       end
       else begin
        n[ri][2-j].v = 24;
        n[i][(j+1)%3].v = ((t[ri][(j+1)%3].f - t[ri][ci%3].f) | t[1][ci%3].k);
       end
       n[i][j].k = acc;
      end
      1: begin
       case (m)
        0: begin
         n[3-i][1].v[2:2] = (1 & x[3]);
         n[(i+1)%4][2-j].f = t[ri][j].f;
         n[3-i][2-j].v = x[i];
        end
        1: begin
         n[ri][2-j].k = n[3][ci%3].f;
         acc += (0 & t[ri][2-j].v);
         acc = t[ri][0].k;
        end
        default: ;
       endcase
      end
      2: begin
       if (en[3-i]) begin
        n[i][j].k = t[3-i][(j+1)%3].v;
       end
       else begin
        n[ri][ci%3] = t[2][j];
        n[ri][j].f = x[ri];
       end
       acc = n[3-i][2-j].k;
       if (m[0]) continue;
      end
      default: begin n[ri][j].f = ((x[3-i] ^ acc) + x[3-i]); end
     endcase
     if (m[0]) continue;
     n[i][ci%3].k = 1;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
