module g101 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     n[(i+1)%4][j].f = acc;
    end
    else begin
     case (ci)
      0: begin
       n[ri][1] = t[1][0];
       case (m)
        0: begin
         n[ri][j].f = n[ri][ci].v;
        end
        1: begin
         n[(i+1)%4][j].v[2:0] = x[i];
         n[ri][ci].v[m] = t[(i+1)%4][(j+1)%2].v;
         n[i][1].v = t[3-i][1-j].k;
        end
        default: begin n[(i+1)%4][1-j].k = (t[ri][ci].v - n[2][ci].f); end
       endcase
      end
      1: begin
       n[ri][1].f = 3;
       if (en[ri]) begin
        n[0][ci].k = 1;
       end
      end
      default: ;
     endcase
     n[ri][1].v[m] = 1;
    end
    if (en[0]) begin
     if (n[3][ci].k) continue;
     if (|acc) begin
      n[ri][ci] = n[3-i][(j+1)%2];
      if (i == 3-i) begin
       n[(i+1)%4][ci].v = t[1][j].k;
      end
      if (m[0]) continue;
     end
     n[3-i][ci].v[m] = 0;
    end
    else begin
     if (j < 1-j) begin
      case (t[i][ci].f)
       0: begin
        n[ri][(j+1)%2].k = acc;
       end
       default: ;
      endcase
      if (i == 3) begin
       n[3-i][(j+1)%2] = '{v: n[(i+1)%4][ci].f, f: (acc - t[i][ci].f), k: n[2][0].k < n[(i+1)%4][1].v};
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
