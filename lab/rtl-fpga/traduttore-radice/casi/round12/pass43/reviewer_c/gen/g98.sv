module g98 #(parameter R=3, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      case (m)
       0: begin
        if (i == ri%3) begin
         n[2-i][(j+1)%4].v[m] = x[2];
        end
        if (j < 1) continue;
        case (m)
         0: begin
          n[2-i][ci] = n[(i+1)%3][3-j];
         end
         default: ;
        endcase
       end
       1: begin
        case (t[2-i][(j+1)%4].f)
         0: begin
          n[ri%3][0].k = (0 - n[1][ci].k);
          n[2][3-j].f = x[1];
         end
         default: ;
        endcase
        n[ri%3][ci].v = t[i][j].v;
       end
       2: begin
        n[(i+1)%3][3-j].f = 3;
        if (|acc) begin
         n[1][j].k = ((x[ri%3] + t[1][ci].k) ^ (acc | t[(i+1)%3][(j+1)%4].v));
        end
        else begin
         n[i][3-j].k = n[i][ci].k;
         acc += (t[2-i][ci].k & (t[2][ci].k | n[i][j].k));
        end
       end
       default: begin n[2][(j+1)%4].f = t[i][3-j].f; end
      endcase
      if (x[2-i] != x[2-i]) begin
       if (n[(i+1)%3][ci].k) continue;
       if (|acc) begin
        n[ri%3][3].v = acc;
        n[ri%3][ci].f = t[ri%3][(j+1)%4].k;
       end
      end
      else begin
       n[i][(j+1)%4].f = x[ri%3];
       n[0][ci] = n[i][3-j];
       case (m)
        0: begin
         acc += n[ri%3][ci].v;
         n[(i+1)%3][j].v[2:1] = 0;
         acc = 38;
        end
        1: begin
         n[(i+1)%3][ci].v = 3;
         n[i][j].v = 1;
        end
        default: ;
       endcase
      end
      if (en[ri%3]) begin
       n[2][j].v = t[(i+1)%3][ci].v;
       if (m[0]) break;
      end
      else begin
       if (i == ri%3) continue;
      end
     end
     1: begin
      acc += (24 & acc);
      n[2-i][j].v = t[(i+1)%3][ci].f;
     end
     2: begin
      n[(i+1)%3][ci].f = n[i][ci].f;
     end
     default: begin n[i][(j+1)%4].f = acc; end
    endcase
    if (|acc) continue;
    if (i == i) begin
     if (n[2][3-j].k) begin
      n[2-i][(j+1)%4].v = n[0][3-j].f;
      if (m[0]) begin
       n[0][ci].v[1:1] = x[ri%3];
       acc += n[2-i][2].k;
       n[0][1].v = acc;
      end
      case (t[ri%3][(j+1)%4].f)
       0: begin
        n[0][ci] = '{v: acc, f: (t[(i+1)%3][3].v | t[ri%3][j].v), k: |acc};
        acc = n[ri%3][ci].k;
        n[ri%3][ci].f = x[i];
       end
       1: begin
        n[2-i][j] = t[(i+1)%3][(j+1)%4];
       end
       default: ;
      endcase
     end
     else begin
      if (j < ci) begin
       acc += x[2-i];
       acc = n[(i+1)%3][ci].k;
      end
     end
     n[ri%3][3-j].f = (5 & acc);
     n[(i+1)%3][j].k = x[(i+1)%3];
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      case (m)
       0: begin
        if (x[(i+1)%3] < t[i][j].k) begin
         n[(i+1)%3][3-j].f = ((n[2-i][(j+1)%4].f & acc) & t[i][j].v);
         n[(i+1)%3][ci].k = 1;
        end
        if (j < j) begin
         n[(i+1)%3][(j+1)%4].f = 3;
         n[ri%3][ci].v[m] = 1;
         acc = (n[(i+1)%3][ci].v ^ n[2-i][ci].k);
        end
        if (|acc) begin
         n[ri%3][(j+1)%4].f = x[(i+1)%3];
         acc = t[ri%3][0].v;
         n[0][ci].v[m] = t[ri%3][(j+1)%4].k;
        end
        else begin
         acc = n[2-i][3-j].f;
         n[ri%3][3-j].f = t[2-i][(j+1)%4].f;
         n[2-i][j].f = t[2][ci].v;
        end
       end
       1: begin
        if (t[2][3-j].k) continue;
       end
       2: begin
        n[(i+1)%3][ci].k = t[ri%3][ci].k;
        n[ri%3][3-j].k = x[(i+1)%3];
       end
       default: ;
      endcase
      acc += t[ri%3][j].f;
      if (|acc) begin
       if (t[i][ci].k) continue;
       if (en[(i+1)%3]) begin
        n[ri%3][3-j].f = t[i][ci].v;
        acc = (t[ri%3][(j+1)%4].k & t[ri%3][1].f);
       end
       else begin
        n[(i+1)%3][(j+1)%4].k = x[2-i];
       end
      end
      else begin
       n[1][1].v[1:0] = (t[ri%3][ci].v ^ acc);
      end
     end
     1: begin
      if (t[ri%3][0].f >= (t[ri%3][0].v + (t[2-i][ci].v ^ x[ri%3]))) continue;
     end
     default: ;
    endcase
    if (|acc) begin
     if (t[ri%3][3].v != (11 + t[ri%3][3-j].f)) begin
      if (en[1]) begin
       n[1][j].v = acc;
       n[i][ci].k = t[2-i][(j+1)%4].f;
       n[(i+1)%3][j].k = x[ri%3];
      end
      case (ci)
       0: begin
        n[0][j].v = (n[2-i][1].f - t[2][2].f);
       end
       1: begin
        n[1][1] = '{v: t[i][ci].f, f: t[i][0].v, k: acc >= acc};
        n[(i+1)%3][j].k = n[ri%3][(j+1)%4].k;
       end
       2: begin
        n[2-i][3-j] = t[2][(j+1)%4];
       end
       default: begin n[ri%3][ci].k = acc; end
      endcase
      if (m[0]) begin
       n[ri%3][ci].k = x[2-i];
      end
      else begin
       acc = 7;
       n[i][(j+1)%4].v[2:0] = x[ri%3];
      end
     end
     n[1][ci].v = (x[ri%3] & t[(i+1)%3][3].v);
     case (ci)
      0: begin
       if (t[2-i][1].k) begin
        n[2-i][j].v[m] = (1 ^ (x[2-i] - 0));
        n[ri%3][ci].f = x[ri%3];
        n[2-i][3-j].k = 0;
       end
       acc += x[(i+1)%3];
      end
      1: begin
       case (ci)
        0: begin
         n[ri%3][j] = t[0][j];
         n[2-i][ci].f = (t[2-i][3].v ^ t[(i+1)%3][(j+1)%4].v);
        end
        1: begin
         n[(i+1)%3][(j+1)%4].v[m] = n[2-i][2].v;
         n[1][ci].v = x[1];
        end
        2: begin
         n[ri%3][3-j].v[1:0] = t[2][ci].f;
         n[ri%3][ci].v = ((acc + (((n[2-i][(j+1)%4].f & n[ri%3][3-j].k) & acc) | 1)) & acc);
         n[ri%3][0] = '{v: t[ri%3][j].k, f: (2 | t[ri%3][3-j].f), k: j < (j+1)%4};
        end
        default: ;
       endcase
       n[0][3-j].k = (t[0][j].v ^ x[1]);
       case (t[ri%3][ci].f)
        0: begin
         n[i][j].k = acc;
        end
        1: begin
         n[ri%3][3-j].f = n[2-i][(j+1)%4].f;
         acc = t[0][ci].v;
        end
        default: begin n[i][ci].v = (n[2-i][(j+1)%4].v & (x[ri%3] & t[ri%3][ci].k)); end
       endcase
      end
      2: begin
       if (n[2-i][j].k) begin
        n[ri%3][ci] = t[2-i][3-j];
        acc = 55;
       end
       else begin
        n[ri%3][ci].v[3:2] = x[i];
       end
      end
      default: ;
     endcase
    end
    if (j < j) begin
     if (x[2-i] == 4) continue;
     n[0][3-j].k = x[2-i];
    end
    else begin
     if (m[0]) begin
      if (m[0]) begin
       n[2-i][3-j].f = x[0];
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
