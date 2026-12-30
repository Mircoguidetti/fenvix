module g39 #(parameter R=2, C=3, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      n[1][0].k = x[ri];
     end
     1: begin
      if (x[ri] < 15) begin
       case (ci)
        0: begin
         n[ri][(j+1)%3].k = acc;
        end
        1: begin
         acc += t[i][ci%3].k;
        end
        default: ;
       endcase
       n[1-i][2-j].k = ((((x[(i+1)%2] & n[(i+1)%2][j].v) ^ t[i][ci%3].v) | (n[(i+1)%2][ci%3].v + (x[i] - n[(i+1)%2][2].v))) ^ t[0][(j+1)%3].v);
       n[1-i][0].v[m] = n[ri][j].f;
      end
      else begin
       if (t[i][1].k) continue;
      end
     end
     2: begin
      if (j < ci%3) continue;
      if (j < j) continue;
      case (t[0][j].f)
       0: begin
        if (|acc) begin
         n[1-i][2].v = t[ri][ci%3].v;
        end
        else begin
         n[i][2-j].k = acc;
         n[0][ci%3].v = t[1-i][j].v;
         n[i][ci%3].v[7:7] = n[1][0].f;
        end
       end
       default: ;
      endcase
     end
     default: begin n[(i+1)%2][(j+1)%3] = '{v: x[(i+1)%2], f: 6, k: n[0][2-j].k}; end
    endcase
    if (i == 0) begin
     case (n[0][ci%3].f)
      0: begin
       if (i == (i+1)%2) begin
        n[ri][ci%3].v = (acc - t[(i+1)%2][2-j].f);
        acc += (t[ri][ci%3].k | n[1-i][2-j].v);
       end
       if (n[ri][2-j].k) break;
      end
      1: begin
       n[ri][ci%3] = '{v: x[i], f: t[ri][2-j].v, k: |acc};
       n[1-i][2-j].v[10:6] = (t[ri][ci%3].k & n[i][ci%3].v);
      end
      2: begin
       case (t[ri][j].f)
        0: begin
         acc = acc;
         n[0][(j+1)%3] = '{v: (x[ri] & t[1-i][0].k), f: ((t[ri][0].k - t[ri][1].f) + (t[ri][ci%3].f + t[(i+1)%2][ci%3].v)), k: en[ri]};
        end
        1: begin
         n[1-i][ci%3].k = acc;
        end
        2: begin
         n[1][j].v[3:0] = x[ri];
        end
        default: ;
       endcase
       n[ri][(j+1)%3].v[1:1] = t[1-i][ci%3].k;
      end
      default: ;
     endcase
     if (m[0]) begin
      if (m[0]) begin
       n[(i+1)%2] = n[1-i];
       n[i][(j+1)%3] = t[1][ci%3];
       acc = x[ri];
      end
      else begin
       n[0][j] = '{v: n[0][2-j].f, f: (5 ^ x[ri]), k: i == 1-i};
       n[ri][0].f = t[(i+1)%2][1].v;
      end
     end
     n[0][(j+1)%3].f = 2;
    end
    else begin
     acc += (n[i][1].k | acc);
     n[1][j].v = t[i][ci%3].f;
    end
    n[1-i][j] = t[(i+1)%2][j];
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[i][1].k) begin
     case (ci)
      0: begin
       n[i][j].v = t[(i+1)%2][ci%3].v;
       n[1] = n[(i+1)%2];
      end
      1: begin
       if (i == ri) begin
        n[i][(j+1)%3].k = x[1];
       end
       else begin
        n[i][ci%3] = t[i][ci%3];
        n[ri][j].v[m] = 1;
       end
      end
      default: begin n[1-i][ci%3].v = 58; end
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
