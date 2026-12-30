module g137 #(parameter R=2, C=2, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[1][(j+1)%2].f = x[i];
    if (m[0]) begin
     acc = ((t[1-i][ci].v & 15) ^ t[i][ci].f);
     n[ri][1-j].v[4:1] = ((t[0][1-j].k - x[ri]) | acc);
     if (i == (i+1)%2) break;
    end
    else begin
     n[ri][ci].v = (t[(i+1)%2][(j+1)%2].f - t[i][ci].v);
     acc += n[1-i][1-j].f;
     case (ci)
      0: begin
       acc = t[ri][ci].f;
       case (n[1-i][(j+1)%2].f)
        0: begin
         acc = x[1];
         n[ri][1-j] = t[ri][ci];
        end
        default: ;
       endcase
       acc = acc;
      end
      default: begin n[1-i][ci].f = 4; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
