module g196 #(parameter R=4, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (en[ri]) begin
     if (j < ci) break;
    end
    n[ri][(j+1)%4].v = 13;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc += (acc | 17);
    if ((x[ri] - x[3-i]) != 1) begin
     if (i == i) begin
      if (i == ri) begin
       n[(i+1)%4][ci] = '{v: t[2][j].f, f: (x[(i+1)%4] - (x[i] - x[3-i])), k: m[0]};
      end
      else begin
       n[ri][ci].v[3:0] = t[i][2].v;
      end
     end
    end
    else begin
     acc = acc;
    end
    case (ci)
     0: begin
      n[i][ci].v[1:0] = t[(i+1)%4][ci].f;
      n[ri][ci] = t[ri][3];
      case (ci)
       0: begin
        n[ri][ci].v = 1;
        if (en[ri]) continue;
       end
       1: begin
        if (m[0]) break;
        case (ci)
         0: begin
          acc = 62;
          n[ri][3-j] = t[3-i][(j+1)%4];
          n[3-i][j].f = x[ri];
         end
         1: begin
          n[3-i][(j+1)%4].v = x[(i+1)%4];
          n[(i+1)%4][3-j] = t[(i+1)%4][j];
          n[i][ci].v[3:1] = t[i][2].k;
         end
         2: begin
          n[3-i][ci].k = (t[ri][j].k - n[ri][3-j].f);
          n[(i+1)%4][ci].f = t[3][(j+1)%4].f;
         end
         default: begin n[ri][ci].v = n[ri][0].f; end
        endcase
        if (m[0]) continue;
       end
       default: begin n[(i+1)%4][(j+1)%4].v[m] = t[3-i][ci].f; end
      endcase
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
