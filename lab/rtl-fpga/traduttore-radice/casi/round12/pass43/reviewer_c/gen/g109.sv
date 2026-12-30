module g109 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (x[i] == x[1]) begin
     acc = x[i];
     case (t[(i+1)%3][0].f)
      0: begin
       n[i][0].f = 1;
       if (14 < 1) break;
      end
      1: begin
       n[i][0] = '{v: n[1][ci].f, f: t[ri%3][1-j].v, k: j < ci};
       case (m)
        0: begin
         n[ri%3][1-j].v = t[2][ci].v;
         n[ri%3][ci].k = ((n[ri%3][0].v | acc) + (0 - n[i][j].v));
         n[2-i][ci] = t[(i+1)%3][j];
        end
        default: begin n[(i+1)%3][ci].k = 0; end
       endcase
      end
      2: begin
       acc = n[0][ci].k;
      end
      default: ;
     endcase
     if ((x[2-i] - 0) < 11) begin
      if (m[0]) begin
       acc += n[2-i][j].k;
       n[ri%3][ci].v[m] = acc;
       n[ri%3][ci].f = t[i][1-j].k;
      end
      else begin
       n[ri%3][ci].v = acc;
       n[ri%3][1-j].k = 1;
      end
      if (t[ri%3][ci].f == acc) begin
       acc = (t[ri%3][1].k & x[i]);
       n[2-i][j].v = (t[ri%3][(j+1)%2].v - n[2-i][j].v);
      end
      case (m)
       0: begin
        n[2][ci].k = t[ri%3][1-j].f;
        acc = t[(i+1)%3][(j+1)%2].k;
        n[0][ci].f = 6;
       end
       1: begin
        acc = (t[i][1-j].k ^ (n[1][1-j].v + t[(i+1)%3][j].f));
       end
       default: begin n[(i+1)%3][(j+1)%2].v[6:4] = acc; end
      endcase
     end
     else begin
      n[2-i][j].f = 4;
     end
    end
    else begin
     n[0][j].k = t[0][ci].v;
     if (8 == n[2-i][1-j].f) begin
      n[ri%3][ci].v = (x[2-i] ^ acc);
      n[2][ci].v[m] = acc;
      n[(i+1)%3][ci] = '{v: t[i][0].f, f: x[i], k: en[ri%3]};
     end
    end
    case (m)
     0: begin
      if (en[ri%3]) begin
       if (x[1] == t[i][(j+1)%2].k) begin
        n[(i+1)%3][1] = t[(i+1)%3][(j+1)%2];
        n[ri%3][(j+1)%2].f = (n[(i+1)%3][(j+1)%2].v & (n[1][(j+1)%2].v & acc));
       end
       case (ci)
        0: begin
         n[ri%3][ci] = '{v: t[ri%3][(j+1)%2].f, f: x[ri%3], k: en[2-i]};
         n[(i+1)%3][1] = n[(i+1)%3][(j+1)%2];
         n[ri%3][ci] = '{v: t[2-i][(j+1)%2].v, f: x[ri%3], k: acc >= 3};
        end
        1: begin
         n[i][ci].v[11:9] = t[2][ci].k;
        end
        default: begin n[ri%3][j].v = (acc | 22); end
       endcase
       if (m[0]) begin
        n[ri%3][j].v = t[2][ci].k;
        acc = t[0][j].v;
        acc = (x[(i+1)%3] & (acc ^ (t[2-i][(j+1)%2].v & t[(i+1)%3][1].v)));
       end
       else begin
        n[ri%3][ci].v = n[ri%3][1-j].f;
        n[ri%3][0].f = x[(i+1)%3];
       end
      end
      else begin
       if (en[ri%3]) begin
        n[i][0].k = acc;
        n[2-i][ci].v = x[1];
        n[i][ci].v = n[1][ci].f;
       end
       n[0][ci].k = 0;
       case (t[0][1-j].f)
        0: begin
         n[ri%3][ci].k = x[0];
         n[2][0].f = ((n[1][(j+1)%2].v + acc) + t[1][j].k);
         acc += x[(i+1)%3];
        end
        1: begin
         n[i][j].f = acc;
        end
        default: ;
       endcase
      end
      if (t[i][ci].v == t[(i+1)%3][1].k) begin
       n[1][1-j].v[m] = t[ri%3][ci].k;
       case (t[2-i][1].f)
        0: begin
         n[ri%3][ci].k = acc;
         acc += (38 ^ n[(i+1)%3][0].k);
        end
        1: begin
         n[ri%3][(j+1)%2].k = t[ri%3][1-j].f;
         n[(i+1)%3][(j+1)%2].k = t[ri%3][0].k;
        end
        2: begin
         acc = t[0][(j+1)%2].f;
         n[2][1-j].k = (acc - n[2-i][(j+1)%2].v);
        end
        default: ;
       endcase
      end
      if (en[(i+1)%3]) continue;
     end
     default: ;
    endcase
    if (t[ri%3][1-j].k) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
