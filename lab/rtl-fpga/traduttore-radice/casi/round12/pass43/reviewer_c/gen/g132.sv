module g132 #(parameter R=3, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      if (i == ri%3) begin
       case (t[ri%3][1].f)
        0: begin
         n[ri%3][ci].k = 0;
        end
        1: begin
         n[(i+1)%3][ci].f = (t[(i+1)%3][1-j].v & t[ri%3][1-j].v);
         n[ri%3][(j+1)%2].v = acc;
        end
        default: ;
       endcase
       if (x[(i+1)%3] < acc) begin
        n[1][j].k = 1;
        n[ri%3][j] = '{v: (t[ri%3][ci].v ^ x[2-i]), f: x[ri%3], k: |acc};
        n[ri%3][1-j].v[7:7] = acc;
       end
       n[ri%3][1-j].v = t[ri%3][0].v;
      end
     end
     1: begin
      if (n[ri%3][1-j].k) begin
       if (m[0]) continue;
      end
      else begin
       if (m[0]) begin
        acc = n[i][j].v;
        n[i][1].f = (t[ri%3][ci].k + (t[2-i][ci].f | x[(i+1)%3]));
        n[1][1-j].k = t[ri%3][(j+1)%2].v;
       end
      end
      n[2-i] = n[i];
     end
     default: begin n[i][(j+1)%2].v[m] = 1; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
