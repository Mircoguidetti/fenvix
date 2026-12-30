module g194 #(parameter R=4, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[3][(j+1)%2].f)
     0: begin
      n[ri][ci].k = ((x[(i+1)%4] ^ (n[(i+1)%4][(j+1)%2].f + t[3-i][ci].f)) | 0);
      if (j < 1-j) begin
       if (t[(i+1)%4][1-j].k != (n[ri][(j+1)%2].k | n[3-i][j].k)) begin
        n[ri][1-j].k = t[ri][(j+1)%2].f;
        n[i][1].k = acc;
       end
       else begin
        n[3][j] = t[3-i][(j+1)%2];
        n[i][ci].v[m] = x[ri];
       end
       if (m[0]) begin
        n[0][ci].v[m] = (acc | t[i][j].k);
       end
       else begin
        n[ri][1-j] = '{v: t[3-i][ci].f, f: x[(i+1)%4], k: en[ri]};
        n[(i+1)%4][j].v[7:2] = x[ri];
        n[(i+1)%4][(j+1)%2] = t[ri][ci];
       end
       n[3-i][ci].v[m] = t[2][1-j].k;
      end
      else begin
       n[i][1-j].v[13:6] = (n[ri][ci].f + t[1][ci].f);
       case (m)
        0: begin
         n[(i+1)%4][1].k = ((1 & x[i]) | t[2][1-j].v);
         n[ri][(j+1)%2].k = (n[ri][j].v ^ 0);
         n[i] = t[ri];
        end
        default: ;
       endcase
       n[ri][0] = n[i][(j+1)%2];
      end
      if (n[3-i][ci].k) begin
       if (t[(i+1)%4][ci].f != 3) begin
        n[ri][ci].v = (t[1][1].v ^ x[i]);
        n[ri][0].f = n[i][ci].f;
        n[(i+1)%4][j].k = acc;
       end
       if (en[3-i]) begin
        n[0][ci].v = x[(i+1)%4];
       end
       else begin
        n[(i+1)%4][j].v[3:0] = n[(i+1)%4][1-j].f;
        n[ri][ci].v[m] = (1 - (t[ri][ci].v & acc));
        n[2][ci].f = x[i];
       end
       if (|acc) begin
        n[i] = t[2];
        n[ri][1-j].v[m] = t[ri][ci].v;
        n[3-i][(j+1)%2].f = acc;
       end
       else begin
        n[3-i] = t[3-i];
        n[(i+1)%4][1-j].f = (x[(i+1)%4] & 7);
        acc += n[3-i][ci].v;
       end
      end
     end
     default: begin n[3-i][1] = t[3-i][ci]; end
    endcase
    if (m[0]) begin
     if (acc < t[0][(j+1)%2].v) continue;
    end
    else begin
     if (i == (i+1)%4) continue;
     case (ci)
      0: begin
       if (n[3-i][1-j].k) begin
        n[3][j].k = 0;
       end
       else begin
        n[ri][j].k = acc;
       end
       if (j < j) begin
        n[(i+1)%4][0].v = (n[ri][ci].v | t[ri][j].k);
       end
       else begin
        n[i][ci].v[13:4] = (x[3] | (t[3-i][ci].k | (n[1][(j+1)%2].f & x[(i+1)%4])));
       end
      end
      1: begin
       if (((t[(i+1)%4][ci].v ^ acc) | t[ri][(j+1)%2].k) >= n[ri][1].k) begin
        acc += t[3-i][ci].k;
        n[ri][1].v[5:3] = n[ri][0].f;
       end
       else begin
        n[i][0].v[m] = 1;
       end
       if (en[2]) begin
        acc = n[ri][(j+1)%2].f;
        n[i][j].v = x[3-i];
       end
       else begin
        n[1][(j+1)%2].f = 7;
       end
      end
      default: begin n[ri] = n[i]; end
     endcase
    end
    if (m[0]) continue;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == 3) continue;
    n[ri][1-j] = '{v: 24, f: acc, k: j < ci};
    if (en[(i+1)%4]) begin
     case (t[3][ci].f)
      0: begin
       n[ri][1].f = (x[(i+1)%4] ^ t[(i+1)%4][(j+1)%2].f);
      end
      1: begin
       n[3-i][ci].v = t[3-i][ci].k;
       if (|acc) begin
        acc += 34;
        n[3-i][(j+1)%2].k = n[i][ci].v;
       end
      end
      default: begin n[i][j].v = 24; end
     endcase
     n[ri][(j+1)%2].k = n[i][1].v;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
