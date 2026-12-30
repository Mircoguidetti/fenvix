module g161 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (t[ri][0].f)
     0: begin
      case (ci)
       0: begin
        if (m[0]) continue;
        if (en[ri]) begin
         n[i][(j+1)%2].v = t[i][1-j].k;
         n[1][1-j].v[14:13] = x[(i+1)%4];
        end
       end
       1: begin
        n[ri][ci].v[m] = x[(i+1)%4];
       end
       2: begin
        case (m)
         0: begin
          n[1][(j+1)%2].k = n[3][1-j].v;
         end
         1: begin
          n[(i+1)%4][1-j] = '{v: t[ri][ci].v, f: n[ri][1].f, k: t[i][ci].k >= t[(i+1)%4][(j+1)%2].f};
          n[i][1].f = (0 & ((t[ri][(j+1)%2].v | n[3][1-j].k) & acc));
         end
         default: begin n[ri][ci].v = 14; end
        endcase
        if (i == ri) begin
         n[0][1-j].k = n[(i+1)%4][1].v;
         n[3][1-j].f = t[(i+1)%4][j].v;
         n[3-i][(j+1)%2].v[m] = (x[ri] ^ n[i][ci].k);
        end
        else begin
         n[(i+1)%4][1-j].f = t[3-i][0].k;
         acc = t[i][1].f;
        end
        if (t[ri][(j+1)%2].k) begin
         n[i][(j+1)%2].k = 1;
        end
        else begin
         n[0] = t[ri];
         n[i][j].k = (x[ri] & acc);
         n[3-i][j].k = n[ri][(j+1)%2].f;
        end
       end
       default: ;
      endcase
      if (m[0]) begin
       n[ri][ci] = t[i][(j+1)%2];
       if (|acc) continue;
       n[(i+1)%4][ci].k = x[i];
      end
      else begin
       if (m[0]) continue;
       if (|acc) begin
        n[0] = t[2];
        n[ri][j].k = x[3-i];
        n[i][1-j].v[m] = 1;
       end
      end
     end
     default: begin n[2][(j+1)%2].v = t[i][j].f; end
    endcase
    if (j < j) begin
     n[ri][j].k = (0 & t[i][ci].k);
     if (x[(i+1)%4] == t[1][j].v) break;
    end
    else begin
     n[(i+1)%4][ci].v[9:7] = x[(i+1)%4];
    end
    n[ri][ci] = n[(i+1)%4][(j+1)%2];
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci) begin
     n[ri][(j+1)%2].k = t[i][1-j].k;
     n[ri] = t[ri];
    end
    if (j < 1-j) begin
     acc += (acc ^ x[3-i]);
     if (m[0]) begin
      acc += t[ri][(j+1)%2].k;
     end
    end
    else begin
     if (m[0]) break;
     n[ri][(j+1)%2].k = t[ri][j].v;
     n[ri][ci].k = acc;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
