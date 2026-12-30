module g100 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      if (en[(i+1)%2]) break;
      case (ci)
       0: begin
        if (en[1]) continue;
        n[(i+1)%2][ci%3] = '{v: t[(i+1)%2][(j+1)%3].v, f: t[0][2].v, k: en[ri]};
       end
       1: begin
        if (|acc) begin
         n[ri][2-j] = t[1][j];
         acc = acc;
         n[ri][(j+1)%3].v[1:1] = t[ri][ci%3].f;
        end
       end
       2: begin
        if (en[1-i]) begin
         n[ri][ci%3].k = t[0][ci%3].f;
         acc += t[(i+1)%2][(j+1)%3].v;
        end
        else begin
         n[i][ci%3].f = t[1-i][2].f;
        end
        if (j < 2-j) begin
         n[i][2-j].f = ((n[1-i][2-j].v & t[(i+1)%2][j].v) + t[i][2-j].k);
         acc = t[(i+1)%2][j].k;
        end
       end
       default: ;
      endcase
      if (|acc) begin
       if (m[0]) begin
        n[i][1].f = acc;
        n[0][j].k = t[1-i][ci%3].v;
       end
       else begin
        n[(i+1)%2][ci%3].k = n[1-i][ci%3].k;
        n[(i+1)%2][2-j] = '{v: n[ri][(j+1)%3].v, f: x[ri], k: i == ri};
        n[i][ci%3].v[9:1] = 5;
       end
       if (m[0]) continue;
       if (m[0]) begin
        n[i][2-j].v = t[1-i][(j+1)%3].k;
       end
       else begin
        acc += 40;
        n[i][ci%3] = n[ri][ci%3];
        n[i][0].v[1:1] = (n[1-i][(j+1)%3].f & t[i][2-j].f);
       end
      end
      else begin
       n[ri][j] = n[1-i][ci%3];
       if (i == 0) begin
        n[i][j].v[11:4] = acc;
        n[ri][2-j].v[m] = t[1-i][1].v;
       end
       n[ri][(j+1)%3].v[2:0] = t[(i+1)%2][1].k;
      end
     end
     default: begin n[1-i][2-j].v[m] = (1 - acc); end
    endcase
    n[i][2-j].v = x[1-i];
    if (i == ri) begin
     if (|acc) begin
      if (m[0]) begin
       n[ri][ci%3].v = x[ri];
       acc += t[ri][ci%3].k;
      end
     end
     else begin
      n[(i+1)%2][1].k = acc;
     end
     case (ci)
      0: begin
       n[ri][ci%3].v = t[0][2-j].v;
      end
      1: begin
       case (ci)
        0: begin
         n[ri][j] = '{v: t[(i+1)%2][j].f, f: t[1-i][ci%3].k, k: en[ri]};
         n[1-i][2-j].v = n[ri][ci%3].f;
         n[ri] = t[1-i];
        end
        default: ;
       endcase
       case (t[ri][ci%3].f)
        0: begin
         acc += t[(i+1)%2][2-j].f;
         n[0][ci%3].v[3:1] = 3;
        end
        1: begin
         n[1-i][ci%3].k = n[ri][ci%3].f;
         n[ri] = n[ri];
         acc += (n[(i+1)%2][(j+1)%3].v + x[1]);
        end
        default: begin n[0][2-j].v[m] = x[1]; end
       endcase
       if (j < ci%3) begin
        n[ri][ci%3].f = t[ri][j].v;
        n[1-i][ci%3] = '{v: n[ri][j].f, f: acc, k: m[0]};
        n[1-i][ci%3].v[8:1] = t[ri][2-j].k;
       end
      end
      default: ;
     endcase
     case (m)
      0: begin
       n[ri][ci%3].f = 3;
       acc = (t[(i+1)%2][2-j].k & x[ri]);
       if (|acc) begin
        n[ri][ci%3].k = 0;
        n[i][j].v[6:4] = (t[ri][2-j].f ^ acc);
       end
      end
      1: begin
       n[0][0].v[8:7] = 3;
       if (m[0]) begin
        n[1][j].k = ((n[(i+1)%2][ci%3].k | (x[1-i] & x[i])) + n[i][2].k);
        n[i][2] = n[ri][(j+1)%3];
       end
      end
      2: begin
       case (t[ri][j].f)
        0: begin
         acc = 30;
         n[1-i][(j+1)%3].f = t[1][ci%3].k;
         n[ri][1].v[8:1] = n[i][(j+1)%3].k;
        end
        1: begin
         acc = 36;
        end
        2: begin
         n[1][j].k = t[i][1].f;
         n[(i+1)%2][(j+1)%3].f = 2;
         n[1][1].v[3:1] = x[(i+1)%2];
        end
        default: ;
       endcase
       n[1][2].f = t[1-i][ci%3].f;
       if (j < ci%3) begin
        n[ri][(j+1)%3] = n[ri][(j+1)%3];
        n[1-i][(j+1)%3].k = x[ri];
        n[ri][2].v[m] = x[i];
       end
      end
      default: begin n[i][(j+1)%3].v = t[i][(j+1)%3].v; end
     endcase
    end
    else begin
     case (ci)
      0: begin
       n[1-i][(j+1)%3] = '{v: (n[(i+1)%2][1].k + n[(i+1)%2][0].k), f: t[1][ci%3].v, k: |acc};
      end
      default: begin n[ri][(j+1)%3].f = t[1][ci%3].v; end
     endcase
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (i == i) begin
     if (m[0]) begin
      n[(i+1)%2][(j+1)%3].v = t[ri][(j+1)%3].v;
      if (en[ri]) continue;
     end
     else begin
      n[i][2].v = 51;
      if (j < 2-j) begin
       n[(i+1)%2][2-j].f = acc;
       n[ri][1].k = (((t[(i+1)%2][ci%3].f + t[1-i][ci%3].f) + t[ri][ci%3].v) + t[(i+1)%2][(j+1)%3].v);
      end
      else begin
       n[ri][j].k = 0;
       n[i][j] = '{v: (t[(i+1)%2][2-j].v ^ 7), f: n[ri][ci%3].k, k: i == (i+1)%2};
       n[1-i][j].k = acc;
      end
      n[1-i][j].v[6:5] = n[0][1].k;
     end
     if (n[1][j].k) begin
      if (j < 0) begin
       n[i][ci%3].v[m] = acc;
       acc += x[1];
       n[(i+1)%2][ci%3].f = (t[i][ci%3].f | t[ri][ci%3].f);
      end
      else begin
       n[ri][1].v[m] = (t[1-i][2-j].v + t[1][ci%3].k);
       n[ri][ci%3] = '{v: (t[0][2].k ^ x[ri]), f: x[1-i], k: n[ri][j].f == t[1-i][j].f};
      end
     end
     else begin
      n[(i+1)%2][ci%3].k = acc;
     end
     if (j < j) begin
      n[(i+1)%2][ci%3].k = 0;
     end
    end
    n[ri][j].v = t[1][(j+1)%3].v;
    case (n[1-i][2-j].f)
     0: begin
      if (|acc) begin
       if (t[i][1].f >= (n[ri][ci%3].f ^ ((acc | acc) ^ (14 | t[(i+1)%2][ci%3].k)))) begin
        n[ri][0].f = t[0][ci%3].f;
        n[i][j] = n[1-i][2-j];
       end
       n[0][ci%3].k = n[ri][ci%3].v;
       if (m[0]) begin
        n[(i+1)%2][2-j] = t[1][2-j];
       end
      end
     end
     default: begin n[ri][ci%3].v = t[(i+1)%2][(j+1)%3].v; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
