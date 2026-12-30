module g16 #(parameter R=3, C=3, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      case (m)
       0: begin
        acc = x[ri%3];
        if (en[2-i]) begin
         n[1][ci%3].v = (t[i][2-j].v ^ x[2-i]);
         n[ri%3][ci%3].v[1:1] = (x[ri%3] + x[i]);
        end
        else begin
         n[2-i][ci%3] = n[ri%3][ci%3];
        end
        n[ri%3][(j+1)%3].v[6:0] = acc;
       end
       default: ;
      endcase
      if (m[0]) break;
     end
     1: begin
      n[(i+1)%3][j].k = t[0][ci%3].f;
     end
     default: ;
    endcase
    case (m)
     0: begin
      n[(i+1)%3][1].k = t[2][0].v;
      n[0][ci%3].f = ((acc & acc) ^ x[(i+1)%3]);
     end
     1: begin
      if (en[ri%3]) begin
       case (m)
        0: begin
         n[ri%3][ci%3] = '{v: t[2-i][j].k, f: n[i][j].f, k: en[1]};
        end
        1: begin
         n[i][ci%3].v = t[(i+1)%3][ci%3].k;
         n[ri%3][2-j] = t[ri%3][ci%3];
         n[2-i][ci%3].v[8:2] = n[ri%3][ci%3].v;
        end
        default: ;
       endcase
      end
      else begin
       if (en[0]) begin
        n[ri%3][(j+1)%3].v[m] = acc;
       end
       else begin
        acc = t[2][1].v;
        n[(i+1)%3][1].v = x[ri%3];
       end
       if (t[ri%3][0].f == (t[0][ci%3].v | 1)) begin
        n[(i+1)%3][ci%3].f = 6;
       end
       n[ri%3][(j+1)%3].f = 1;
      end
      if (t[ri%3][2].k < (acc ^ 9)) begin
       acc += ((48 & ((x[i] + t[2-i][2-j].f) + x[ri%3])) ^ (acc ^ (((t[i][(j+1)%3].v & t[(i+1)%3][(j+1)%3].f) - t[ri%3][ci%3].v) + ((t[2-i][j].v + acc) | (t[(i+1)%3][(j+1)%3].k & n[0][2-j].k)))));
       if (en[ri%3]) continue;
      end
      if (|acc) continue;
     end
     default: begin n[1][ci%3] = t[(i+1)%3][(j+1)%3]; end
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[2][j].k == 7) continue;
    n[2-i][j].f = ((t[2-i][2-j].f ^ n[i][ci%3].k) | 0);
    acc = t[ri%3][0].v;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
