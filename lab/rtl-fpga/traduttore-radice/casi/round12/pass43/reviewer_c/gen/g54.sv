module g54 #(parameter R=2, C=3, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < 2) begin
     case (m)
      0: begin
       if (i == ri) begin
        n[1][j] = t[1-i][j];
       end
       else begin
        acc = acc;
       end
       if (j < 0) begin
        n[ri][2-j].v[m] = (t[0][2-j].f ^ n[ri][2].f);
       end
       else begin
        acc = n[ri][1].f;
        n[1-i][1].f = (x[(i+1)%2] - x[1-i]);
       end
      end
      1: begin
       if (en[1-i]) break;
       if (en[ri]) begin
        acc += n[(i+1)%2][(j+1)%3].k;
        n[(i+1)%2][0].f = x[i];
       end
       else begin
        n[1][j].v[4:0] = (n[0][ci%3].v + n[ri][j].k);
       end
       if (en[i]) begin
        acc = x[0];
        n[(i+1)%2][j] = '{v: x[ri], f: t[ri][(j+1)%3].v, k: i == ri};
       end
       else begin
        n[ri][ci%3] = n[1][(j+1)%3];
        n[1][ci%3].v[m] = n[1][(j+1)%3].f;
       end
      end
      2: begin
       n[0][2-j].f = t[1-i][1].f;
      end
      default: ;
     endcase
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri][ci%3].v = t[1-i][(j+1)%3].k;
    case (t[0][ci%3].f)
     0: begin
      acc = (n[(i+1)%2][0].k ^ (t[ri][ci%3].v | t[ri][0].f));
     end
     1: begin
      if (en[0]) begin
       if (|acc) continue;
       n[(i+1)%2][2-j].v = acc;
      end
      else begin
       if (i == (i+1)%2) begin
        n[(i+1)%2][2-j].v = (n[1][(j+1)%3].k + t[(i+1)%2][j].f);
        n[i][j].f = t[ri][j].v;
        n[1-i][ci%3].v[m] = acc;
       end
       else begin
        acc = n[ri][(j+1)%3].f;
       end
      end
      acc += 24;
     end
     2: begin
      if (acc >= 1) begin
       n[ri][2-j].v = (n[ri][2-j].k + ((x[1-i] - x[1-i]) | ((t[ri][2-j].f & (n[0][2-j].k & acc)) + n[1][2-j].v)));
       acc = t[ri][2-j].k;
      end
      else begin
       case (t[0][ci%3].f)
        0: begin
         n[ri][2-j] = '{v: (x[i] | acc), f: t[(i+1)%2][ci%3].k, k: m[0]};
         n[1][ci%3].v = (n[(i+1)%2][2-j].f | n[(i+1)%2][ci%3].f);
        end
        1: begin
         n[ri][(j+1)%3].v[6:1] = n[ri][(j+1)%3].k;
         n[1-i][ci%3].v = 1;
        end
        default: ;
       endcase
      end
     end
     default: begin n[ri][j].f = (t[1-i][2-j].v + 3); end
    endcase
    if (m[0]) begin
     if (|acc) begin
      if (|acc) break;
     end
     n[i][(j+1)%3].v[m] = (t[ri][2].k & (t[i][j].f + (t[i][(j+1)%3].v ^ n[1-i][ci%3].k)));
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
