module g73 #(parameter R=3, C=2, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%3][j].v = t[ri%3][1].v;
    if (i == i) begin
     if (en[i]) begin
      if (((t[ri%3][(j+1)%2].v - t[i][ci].k) ^ t[1][1-j].v) >= n[1][ci].f) begin
       n[2-i][j].v = t[1][1-j].v;
       n[ri%3][j].k = (x[i] ^ n[ri%3][(j+1)%2].v);
       acc += acc;
      end
      if (m[0]) begin
       n[(i+1)%3][ci].f = n[ri%3][1-j].f;
       n[1][(j+1)%2].f = (x[0] & t[2-i][ci].k);
       n[ri%3][ci].v[m] = t[ri%3][1].f;
      end
      else begin
       n[i][1-j] = '{v: t[ri%3][j].f, f: t[ri%3][j].f, k: |acc};
      end
     end
     else begin
      case (n[ri%3][ci].f)
       0: begin
        n[i][ci].v = x[i];
        n[2-i][(j+1)%2].k = (t[(i+1)%3][1-j].v + x[ri%3]);
       end
       1: begin
        acc = (t[i][(j+1)%2].k ^ n[(i+1)%3][1-j].f);
        n[ri%3][j] = '{v: (x[2] & n[2-i][(j+1)%2].k), f: t[1][j].k, k: t[ri%3][j].k};
       end
       2: begin
        n[2-i][1-j].f = t[ri%3][ci].f;
       end
       default: begin acc += (((n[1][ci].v - t[ri%3][j].k) ^ t[ri%3][1].k) ^ t[ri%3][1-j].f); end
      endcase
      if (en[1]) begin
       n[ri%3][(j+1)%2].k = (n[0][(j+1)%2].k & t[ri%3][ci].v);
      end
      n[1][0].v[15:10] = (x[2] - 51);
     end
     n[2][1-j].f = (t[(i+1)%3][(j+1)%2].k & x[2]);
    end
    else begin
     n[i][1-j].f = (x[ri%3] & t[(i+1)%3][1].f);
     if (|acc) begin
      if (j < ci) begin
       n[(i+1)%3][1-j] = '{v: 22, f: n[(i+1)%3][j].k, k: |acc};
      end
      if (j < ci) begin
       n[2][j].v[9:5] = ((t[2-i][ci].k + acc) ^ acc);
       n[ri%3][1-j] = t[0][ci];
      end
      else begin
       acc = t[0][j].v;
       n[i][j] = '{v: (x[i] & t[ri%3][1-j].f), f: x[i], k: |acc};
       n[ri%3][ci] = '{v: (acc + n[ri%3][ci].v), f: 2, k: |acc};
      end
     end
     else begin
      acc = t[1][j].f;
     end
    end
    if (2 != acc) continue;
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      n[2-i][(j+1)%2].v = x[(i+1)%3];
      acc = t[2-i][ci].k;
     end
     default: ;
    endcase
    case (m)
     0: begin
      n[ri%3][ci].v[m] = t[i][ci].v;
      n[ri%3][(j+1)%2].k = (t[ri%3][1].f ^ (((n[ri%3][ci].k & t[i][j].f) + x[2-i]) | (x[ri%3] & acc)));
      n[i][ci].k = x[2-i];
     end
     1: begin
      if (i == 1) begin
       case (ci)
        0: begin
         n[i][1].v[m] = 0;
         n[2-i][1] = t[(i+1)%3][j];
         n[ri%3][1-j] = t[i][ci];
        end
        1: begin
         n[i][j].f = (x[(i+1)%3] | x[2-i]);
        end
        2: begin
         n[ri%3][1-j].f = t[i][(j+1)%2].f;
         n[ri%3][1-j].k = (x[2-i] + t[0][1-j].f);
         n[i][ci] = t[2][(j+1)%2];
        end
        default: begin acc += (x[1] + t[(i+1)%3][ci].k); end
       endcase
       n[2-i][1-j].f = (acc - t[ri%3][1-j].k);
       n[0][1].v[11:4] = n[2-i][0].f;
      end
      else begin
       acc = (t[2-i][j].v ^ 35);
       n[(i+1)%3][ci].v[9:5] = acc;
       case (ci)
        0: begin
         n[ri%3][ci].v = t[2-i][1-j].f;
         n[2-i][ci].k = t[ri%3][ci].f;
         n[i][ci].v[m] = 1;
        end
        1: begin
         n[ri%3][1-j].v[m] = n[i][1].k;
         n[ri%3][0].v = t[ri%3][j].v;
        end
        default: ;
       endcase
      end
      case (ci)
       0: begin
        n[i][ci].v = t[0][0].k;
       end
       default: ;
      endcase
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
