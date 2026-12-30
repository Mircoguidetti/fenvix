module g106 #(parameter R=4, C=3, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (n[3-i][1].f)
     0: begin
      if (m[0]) begin
       n[(i+1)%4][2-j].v[2:1] = t[(i+1)%4][j].f;
       n[ri][ci%3] = '{v: t[ri][1].k, f: n[1][(j+1)%3].v, k: en[3-i]};
      end
      if (en[3-i]) begin
       if (|acc) begin
        n[ri][(j+1)%3].v[3:3] = t[ri][ci%3].k;
        n[ri][ci%3].k = t[3][ci%3].v;
        acc = n[(i+1)%4][ci%3].f;
       end
       else begin
        n[i][1].v = n[3-i][j].k;
        n[3-i][(j+1)%3].v = 0;
        n[ri][j] = n[ri][j];
       end
      end
      else begin
       if (13 < t[(i+1)%4][2-j].v) continue;
       acc = t[ri][1].k;
       n[ri][2-j] = t[ri][2-j];
      end
     end
     1: begin
      n[3][ci%3].v = (t[ri][ci%3].v - n[ri][1].k);
     end
     2: begin
      case (n[i][2-j].f)
       0: begin
        n[i][ci%3].v = (t[2][0].f - acc);
        acc = (t[2][ci%3].v + t[3-i][1].v);
       end
       1: begin
        n[ri][2-j].f = (x[ri] | n[(i+1)%4][0].k);
        if (i == ri) begin
         n[i][ci%3].v[1:1] = n[(i+1)%4][j].k;
         n[ri][ci%3] = t[ri][(j+1)%3];
        end
        else begin
         n[ri][(j+1)%3].v = n[ri][(j+1)%3].k;
         n[ri][j].v[m] = (acc ^ (n[(i+1)%4][2-j].v & 1));
        end
        if (|acc) begin
         n[i][ci%3].k = t[1][(j+1)%3].v;
        end
       end
       2: begin
        case (t[3-i][0].f)
         0: begin
          n[0][2-j] = '{v: t[ri][0].k, f: (x[3-i] ^ 7), k: m[0]};
          acc = ((t[1][ci%3].v ^ acc) + x[i]);
          n[ri][ci%3].v[3:1] = x[3-i];
         end
         1: begin
          acc = x[3];
          n[ri][0] = t[ri][j];
         end
         2: begin
          n[i][ci%3].k = t[1][0].f;
         end
         default: begin n[ri][j].k = 0; end
        endcase
        n[(i+1)%4][j] = '{v: t[ri][1].k, f: (t[3][ci%3].v ^ x[1]), k: j < 2};
       end
       default: begin n[3-i][1].k = t[ri][(j+1)%3].k; end
      endcase
     end
     default: ;
    endcase
    if (i == (i+1)%4) begin
     if (i == ri) begin
      acc = n[3-i][ci%3].v;
     end
     else begin
      if (n[3-i][ci%3].k) begin
       n[i][ci%3].v[3:0] = t[ri][j].f;
       acc = (t[ri][ci%3].k ^ 27);
       n[ri][j].f = (3 + ((x[0] | ((t[3][ci%3].k + 0) | x[3-i])) + t[i][ci%3].v));
      end
      else begin
       n[ri][2-j].f = t[ri][2-j].f;
       acc = n[3][ci%3].k;
       acc = n[i][2].v;
      end
      acc += x[ri];
      acc = 38;
     end
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc = 16;
    if (m[0]) begin
     if (n[1][j].k) begin
      n[ri][2-j].f = t[1][(j+1)%3].v;
     end
     else begin
      if (m[0]) begin
       n[ri][ci%3].k = 0;
       n[ri][0].f = 0;
      end
      else begin
       n[(i+1)%4][j] = '{v: n[ri][ci%3].v, f: acc, k: x[ri] == t[ri][2-j].k};
       n[(i+1)%4][j].v[2:2] = (x[3-i] - x[2]);
      end
     end
     n[(i+1)%4][2-j].f = x[i];
     n[ri][(j+1)%3].v = x[3];
    end
    else begin
     n[3-i][2-j].f = x[3-i];
     if (acc == x[3]) begin
      n[3-i][ci%3] = '{v: 13, f: ((n[ri][ci%3].v ^ t[i][ci%3].k) | t[(i+1)%4][(j+1)%3].f), k: |acc};
      n[1][ci%3].f = t[i][(j+1)%3].f;
      if (|acc) continue;
     end
     else begin
      n[i][2-j].k = t[(i+1)%4][2].k;
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
