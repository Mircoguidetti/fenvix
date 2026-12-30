module g14 #(parameter R=2, C=4, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[ri][3].v = t[1-i][(j+1)%4].f;
    if (m[0]) begin
     n[ri][j] = n[(i+1)%2][3];
     if (i == ri) begin
      if (j < (j+1)%4) continue;
      case (m)
       0: begin
        n[1-i][j].v = n[0][ci].f;
        n[1][3].f = x[1-i];
       end
       1: begin
        n[i][1].k = n[1][3-j].f;
        n[1-i][3-j].k = t[1-i][0].k;
       end
       default: ;
      endcase
      if (|acc) begin
       n[ri][2].k = t[1-i][3-j].k;
      end
     end
     else begin
      if (en[1-i]) begin
       n[i][3-j].v[12:5] = x[(i+1)%2];
       n[(i+1)%2][ci].v = ((((x[ri] | x[1-i]) + (t[i][j].k + ((t[(i+1)%2][ci].k ^ t[ri][3-j].f) + (t[ri][ci].k + (((t[ri][j].f & t[(i+1)%2][j].k) + (t[1-i][(j+1)%4].f + t[0][(j+1)%4].k)) ^ n[0][j].v))))) ^ 36) | x[ri]);
      end
      else begin
       n[0][ci].f = x[1-i];
       n[(i+1)%2] = t[1-i];
       n[ri][2].f = 5;
      end
     end
    end
    case (n[(i+1)%2][(j+1)%4].f)
     0: begin
      case (ci)
       0: begin
        if (((n[1-i][3-j].v ^ (t[0][ci].k | t[ri][j].v)) - x[(i+1)%2]) < t[i][ci].k) begin
         acc = x[ri];
         n[i][3-j] = n[1][ci];
         n[i][ci].v[7:3] = t[1-i][j].v;
        end
        else begin
         n[ri][(j+1)%4].k = x[1-i];
        end
        if (|acc) begin
         n[1-i][ci] = t[(i+1)%2][(j+1)%4];
         n[i][ci].k = 1;
        end
        else begin
         n[(i+1)%2][3-j].v = t[1][(j+1)%4].f;
         n[0][ci].v[12:10] = t[i][ci].v;
        end
        if (i == 1) begin
         n[ri][3-j].v = t[1][ci].v;
         n[ri][ci].v = t[ri][3].k;
        end
       end
       default: begin n[ri][2].f = n[i][ci].v; end
      endcase
      if (en[i]) begin
       n[ri][ci] = n[i][3-j];
      end
      else begin
       n[i][ci].v = x[(i+1)%2];
      end
     end
     default: ;
    endcase
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[i][3-j].k) begin
     n[ri][(j+1)%4] = '{v: t[(i+1)%2][ci].f, f: acc, k: en[ri]};
    end
    else begin
     if (en[i]) continue;
     if (i == (i+1)%2) begin
      if (9 != acc) begin
       n[i][j].f = t[1][ci].v;
       n[(i+1)%2][3].v = t[ri][ci].k;
      end
      n[1][j] = t[i][j];
      n[i][ci].k = n[1][j].v;
     end
     else begin
      if (j < 3-j) begin
       acc = t[1-i][3-j].f;
       n[(i+1)%2][3-j] = t[(i+1)%2][ci];
       n[1-i][3].f = (t[1-i][(j+1)%4].k | ((t[1-i][2].k | acc) | t[(i+1)%2][ci].f));
      end
      if (m[0]) begin
       n[1-i][j].v[m] = (t[i][ci].v ^ x[ri]);
       n[ri][1].k = t[i][3-j].v;
      end
      else begin
       n[ri][(j+1)%4] = n[(i+1)%2][ci];
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
