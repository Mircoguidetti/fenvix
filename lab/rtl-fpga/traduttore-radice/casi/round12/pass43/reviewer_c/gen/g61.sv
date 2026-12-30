module g61 #(parameter R=3, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (ci)
     0: begin
      if (2 == n[ri%3][1-j].f) break;
      case (t[2-i][ci].f)
       0: begin
        if (i == (i+1)%3) begin
         n[i][j].v[14:4] = (t[ri%3][0].v ^ t[i][1-j].f);
        end
        else begin
         n[i][ci].f = 6;
         n[2] = t[i];
        end
        if (|acc) begin
         n[(i+1)%3][1-j].k = x[1];
        end
        else begin
         n[(i+1)%3][(j+1)%2].k = t[(i+1)%3][j].k;
        end
        n[0][1].v[4:3] = x[ri%3];
       end
       default: ;
      endcase
     end
     1: begin
      if (i == ri%3) begin
       acc = (17 & t[2-i][j].k);
       acc = acc;
       n[i][ci] = t[(i+1)%3][1-j];
      end
     end
     default: ;
    endcase
    case (ci)
     0: begin
      n[ri%3][(j+1)%2].k = x[1];
      n[2-i][ci].v[6:3] = 6;
     end
     default: ;
    endcase
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[2-i][(j+1)%2].f = (n[(i+1)%3][j].v & t[ri%3][1].v);
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
