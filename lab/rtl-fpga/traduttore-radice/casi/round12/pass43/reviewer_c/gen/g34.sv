module g34 #(parameter R=4, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[3-i][ci%3].k) continue;
    case (m)
     0: begin
      case (m)
       0: begin
        if (m[0]) begin
         n[1][(j+1)%3].k = t[(i+1)%4][ci%3].k;
         n[0][1].v[m] = n[1][1].f;
        end
       end
       1: begin
        if (|acc) begin
         n[1][(j+1)%3].v[4:1] = t[ri][2-j].v;
         n[ri][2-j].k = 1;
        end
        else begin
         n[(i+1)%4][2].f = x[i];
         n[ri][j].v[m] = t[i][ci%3].v;
         n[1][ci%3].f = acc;
        end
       end
       default: begin acc = t[ri][ci%3].v; end
      endcase
     end
     1: begin
      if (i == ri) begin
       n[ri][(j+1)%3].k = x[1];
       if (m[0]) break;
      end
      else begin
       case (t[ri][(j+1)%3].f)
        0: begin
         n[i][1].f = (t[i][2-j].k & acc);
         n[3-i][(j+1)%3].f = x[i];
         n[i][2-j].f = (t[ri][ci%3].f & acc);
        end
        1: begin
         acc = (acc | t[i][ci%3].v);
        end
        2: begin
         n[3-i][(j+1)%3].f = x[2];
         n[ri][2-j].v[m] = x[3-i];
         n[(i+1)%4][2-j].f = (t[(i+1)%4][ci%3].v ^ n[ri][ci%3].f);
        end
        default: ;
       endcase
       acc += t[3-i][(j+1)%3].k;
      end
     end
     2: begin
      n[ri][ci%3].k = t[3-i][ci%3].k;
      n[ri][ci%3] = t[i][2-j];
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
