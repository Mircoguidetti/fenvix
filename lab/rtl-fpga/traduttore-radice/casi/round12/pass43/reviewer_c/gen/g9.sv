module g9 #(parameter R=3, C=4, W=8)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < 3-j) begin
     if (m[0]) continue;
     case (m)
      0: begin
       n[i][ci].v[1:1] = t[i][(j+1)%4].v;
      end
      default: ;
     endcase
     if (i == ri%3) begin
      if (en[ri%3]) begin
       n[ri%3][ci].f = acc;
       n[2][(j+1)%4].k = x[2-i];
       n[ri%3][3-j].v[1:1] = x[(i+1)%3];
      end
     end
    end
    else begin
     n[(i+1)%3][3-j].f = (n[i][0].f - (x[(i+1)%3] - acc));
     if (en[0]) begin
      acc = 33;
      acc += 1;
      n[2-i][3-j].v[3:1] = x[(i+1)%3];
     end
     case (ci)
      0: begin
       if (|acc) begin
        acc = (x[i] & x[ri%3]);
        n[i][(j+1)%4].f = x[ri%3];
       end
       else begin
        n[ri%3][ci].v[m] = t[2-i][ci].k;
       end
       if (t[i][ci].v != x[ri%3]) begin
        n[(i+1)%3][(j+1)%4].v[m] = t[2][j].k;
        n[ri%3][3].k = n[(i+1)%3][j].v;
        n[ri%3][j] = t[2-i][3-j];
       end
       else begin
        acc += 57;
        n[i][j].v = n[i][0].k;
       end
       if (en[ri%3]) begin
        n[ri%3][j].f = n[ri%3][j].k;
       end
      end
      default: ;
     endcase
    end
    n[ri%3][2].k = t[i][3-j].f;
    if (j < 3) begin
     n[i][3-j].k = t[ri%3][ci].v;
     acc += 42;
    end
    else begin
     if (i == ri%3) begin
      case (m)
       0: begin
        n[i][(j+1)%4].f = t[ri%3][3].v;
        n[ri%3][3-j].v[3:1] = t[ri%3][ci].f;
        n[2-i][ci].k = t[(i+1)%3][3].v;
       end
       1: begin
        n[ri%3][ci].k = t[ri%3][ci].f;
        n[0][3-j] = n[ri%3][1];
        n[ri%3][j].k = ((acc | t[1][ci].f) + ((t[0][ci].f + (x[(i+1)%3] ^ t[(i+1)%3][3-j].k)) ^ n[0][1].f));
       end
       default: ;
      endcase
      case (ci)
       0: begin
        n[i][ci] = t[2-i][ci];
       end
       1: begin
        n[ri%3][3-j] = '{v: (n[ri%3][3-j].v & n[ri%3][3-j].v), f: t[ri%3][ci].k, k: m[0]};
       end
       2: begin
        acc += t[2-i][j].k;
       end
       default: ;
      endcase
     end
     n[i][ci].v[3:2] = x[1];
     case (ci)
      0: begin
       if (i == 2-i) begin
        acc += 41;
        n[i][3-j].v = (((n[ri%3][ci].v + x[(i+1)%3]) | 48) - n[ri%3][(j+1)%4].v);
       end
       if (en[2-i]) begin
        n[ri%3][ci] = '{v: x[i], f: x[ri%3], k: i == i};
        n[2-i][0] = '{v: t[ri%3][ci].k, f: n[ri%3][ci].f, k: n[ri%3][ci].k == t[2][3-j].f};
       end
       acc += x[ri%3];
      end
      1: begin
       if (j < 3-j) continue;
       if (|acc) begin
        n[2-i][3].k = n[i][j].v;
        n[i][3-j] = n[ri%3][(j+1)%4];
       end
      end
      2: begin
       if (n[2-i][3-j].k) continue;
       n[ri%3][1] = t[(i+1)%3][ci];
      end
      default: ;
     endcase
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
