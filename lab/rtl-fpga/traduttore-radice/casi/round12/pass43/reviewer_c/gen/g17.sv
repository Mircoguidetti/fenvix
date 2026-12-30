module g17 #(parameter R=4, C=3, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc = 51;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc = x[3-i];
    if (m[0]) begin
     n[ri][(j+1)%3].k = (((t[ri][j].f | t[i][(j+1)%3].v) ^ x[i]) & n[3-i][2-j].f);
     if (t[3-i][j].v >= t[ri][ci%3].k) continue;
     n[i][ci%3].k = 1;
    end
    else begin
     case (m)
      0: begin
       case (m)
        0: begin
         n[ri][1].v = x[(i+1)%4];
        end
        1: begin
         n[i][2].v[m] = x[(i+1)%4];
         n[i][(j+1)%3].v[2:1] = t[ri][ci%3].v;
         n[ri][ci%3].v = 47;
        end
        default: ;
       endcase
      end
      default: ;
     endcase
     n[i][0].k = (0 + x[ri]);
     n[0][ci%3].k = t[3-i][ci%3].k;
    end
    if (i == i) begin
     case (t[ri][ci%3].f)
      0: begin
       n[1][1].v = t[3-i][(j+1)%3].v;
       if (en[ri]) begin
        n[3][2].k = 0;
        n[2][1].v = 21;
        n[1][2-j].k = acc;
       end
      end
      1: begin
       n[ri][2-j].v = 42;
      end
      default: begin n[(i+1)%4][j].f = t[(i+1)%4][ci%3].f; end
     endcase
     acc = 32;
     n[ri][1].f = (n[i][ci%3].k - t[3][ci%3].k);
    end
    else begin
     if (|acc) begin
      case (n[(i+1)%4][ci%3].f)
       0: begin
        acc = n[ri][ci%3].k;
       end
       default: ;
      endcase
     end
     else begin
      acc = n[(i+1)%4][(j+1)%3].f;
      n[i][2-j].k = 1;
     end
     if (j < ci%3) begin
      case (n[ri][j].f)
       0: begin
        n[(i+1)%4][j].v = t[2][(j+1)%3].f;
        acc = (n[ri][j].k | t[i][2-j].v);
       end
       default: ;
      endcase
     end
     else begin
      n[ri][ci%3].v[4:0] = (t[ri][ci%3].k - (t[ri][(j+1)%3].v - 18));
      case (n[0][0].f)
       0: begin
        n[ri][ci%3] = t[ri][2-j];
        n[3-i][ci%3] = n[ri][(j+1)%3];
       end
       1: begin
        acc = t[2][ci%3].v;
        n[i][ci%3].v[m] = (t[3-i][ci%3].k & x[ri]);
       end
       default: begin n[i][0].k = t[i][0].f; end
      endcase
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
