module g145 #(parameter R=3, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[i][ci].k) begin
     n[1][ci].f = n[i][j].f;
     if (j < 3) begin
      if (13 >= n[2-i][(j+1)%4].v) begin
       n[ri%3][0].v[m] = n[ri%3][3].v;
       n[ri%3][ci].k = (acc ^ x[2-i]);
      end
      if (i == i) begin
       n[2-i][1].v = 3;
       acc += (n[(i+1)%3][1].f & t[ri%3][j].f);
       n[ri%3][j].v[3:2] = 2;
      end
      n[0][j].f = ((1 ^ acc) ^ t[2-i][0].f);
     end
     else begin
      n[2-i][j].v = t[1][ci].k;
      case (n[2-i][(j+1)%4].f)
       0: begin
        n[i][ci] = n[2-i][j];
       end
       1: begin
        n[(i+1)%3][j].v[1:0] = t[ri%3][j].k;
        n[(i+1)%3][(j+1)%4].v[m] = t[0][ci].f;
       end
       default: ;
      endcase
      n[2-i][ci].v = 12;
     end
    end
    else begin
     n[i][j] = '{v: acc, f: (t[i][(j+1)%4].v | x[i]), k: t[2-i][ci].k};
     n[(i+1)%3][j].v[2:0] = acc;
     n[i][(j+1)%4].f = x[ri%3];
    end
    if (i == ri%3) begin
     n[2-i][3] = t[ri%3][3-j];
     n[1][3-j] = '{v: (acc | n[(i+1)%3][ci].f), f: (t[2-i][ci].v & x[2-i]), k: i == i};
    end
    else begin
     n[ri%3][(j+1)%4].v[1:0] = (acc - t[(i+1)%3][ci].k);
     if (8 == x[2-i]) begin
      if (n[2][j].k < 7) begin
       n[i][j].v[1:0] = x[i];
       n[i][3-j] = t[2-i][ci];
      end
      if (t[(i+1)%3][3-j].k) begin
       n[2-i][ci].v = 1;
       n[1][ci].v = n[(i+1)%3][ci].v;
       n[(i+1)%3][(j+1)%4].v = n[i][3-j].f;
      end
      else begin
       n[1][(j+1)%4].f = t[ri%3][j].k;
       acc += x[(i+1)%3];
      end
     end
     n[(i+1)%3][ci] = t[2-i][ci];
    end
    if (i == i) begin
     n[i][(j+1)%4].f = t[0][(j+1)%4].f;
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[ri%3][j].f)
     0: begin
      n[i][ci].k = acc;
     end
     1: begin
      n[1][j].k = t[ri%3][ci].v;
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
