module g67 #(parameter R=2, C=2, W=12)(input logic clk, rst, input logic [0:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = n[ri][0].f;
    n[0][(j+1)%2].f = x[ri];
    case (ci)
     0: begin
      if (i == (i+1)%2) begin
       n[ri][ci].k = n[ri][(j+1)%2].f;
      end
     end
     1: begin
      if (m[0]) begin
       if (i == ri) continue;
       if (t[1][j].k) begin
        acc = (t[ri][j].k + acc);
       end
       else begin
        n[1-i][ci].v = (2 & x[i]);
        acc += ((t[ri][ci].v & x[1-i]) - (n[i][ci].v + x[ri]));
        n[0][ci].k = (1 & x[0]);
       end
       n[ri][j] = '{v: x[1-i], f: t[i][j].v, k: i == 0};
      end
      else begin
       n[1-i][(j+1)%2].v[10:2] = x[ri];
       if (m[0]) begin
        n[i][(j+1)%2] = t[(i+1)%2][ci];
       end
       if (x[1-i] >= x[ri]) begin
        n[1][0].v = acc;
       end
       else begin
        n[1-i][j].v[m] = t[1][1-j].f;
        n[1][j].v = x[(i+1)%2];
        acc += t[ri][j].k;
       end
      end
      n[i][ci].v[5:2] = t[i][1-j].v;
      n[ri][ci] = n[1][j];
     end
     2: begin
      n[(i+1)%2][1-j].k = (t[i][0].k | n[i][ci].k);
      if (m[0]) begin
       n[i][ci] = n[ri][j];
      end
      n[0][1-j] = '{v: n[ri][j].v, f: t[(i+1)%2][ci].f, k: en[ri]};
     end
     default: ;
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    n[ri][0] = '{v: 11, f: t[ri][j].v, k: m[0]};
    if (|acc) continue;
    if (i == ri) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
