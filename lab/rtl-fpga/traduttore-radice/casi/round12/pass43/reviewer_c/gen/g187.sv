module g187 #(parameter R=3, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      n[i] = t[ri%3];
     end
     1: begin
      if (j < (j+1)%3) begin
       if (m[0]) begin
        n[ri%3][2-j].v[13:9] = acc;
        acc = x[2-i];
        n[ri%3][j].v = t[ri%3][ci%3].f;
       end
       else begin
        n[ri%3] = n[2-i];
       end
       acc += x[0];
       n[1][1].v = acc;
      end
      else begin
       n[ri%3][(j+1)%3].v = (n[ri%3][ci%3].f | t[(i+1)%3][(j+1)%3].f);
       case (m)
        0: begin
         n[ri%3][2].f = x[2-i];
         acc += t[2-i][j].v;
         n[2][ci%3] = '{v: x[2], f: t[0][(j+1)%3].f, k: en[1]};
        end
        1: begin
         n[2][(j+1)%3].f = (0 + t[ri%3][(j+1)%3].f);
        end
        2: begin
         n[ri%3][2-j].k = x[2-i];
        end
        default: begin n[(i+1)%3][ci%3].f = x[0]; end
       endcase
       if (j < 2) begin
        acc += 22;
        n[i] = n[2-i];
       end
      end
      if ((acc ^ n[i][j].k) < n[ri%3][ci%3].v) begin
       n[i][ci%3].f = x[2-i];
      end
      if (j < 0) begin
       n[2-i][0] = n[ri%3][ci%3];
      end
      else begin
       if (m[0]) break;
      end
     end
     default: begin acc += t[ri%3][0].v; end
    endcase
    if (x[ri%3] < x[i]) break;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
