module g151 #(parameter R=4, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[0][2-j].k) begin
     n[(i+1)%4][2-j].v = acc;
     n[3-i][2].v = t[ri][ci%3].k;
     if (m[0]) break;
    end
    else begin
     acc = t[i][ci%3].f;
    end
    if (j < 2-j) begin
     if (i == ri) begin
      acc = acc;
     end
     n[3-i][j].k = t[i][ci%3].f;
     if (m[0]) begin
      n[3-i][ci%3].k = x[ri];
      case (m)
       0: begin
        n[(i+1)%4][ci%3].f = acc;
        n[i][0].k = (acc ^ 0);
       end
       1: begin
        n[ri][ci%3] = n[ri][j];
        acc += t[ri][ci%3].v;
        acc = n[3-i][2-j].k;
       end
       2: begin
        n[2][ci%3].f = t[(i+1)%4][(j+1)%3].f;
        n[3-i][0].v[m] = n[ri][2-j].v;
       end
       default: begin n[ri][ci%3].k = x[3-i]; end
      endcase
      acc = 6;
     end
     else begin
      n[(i+1)%4][ci%3].k = acc;
      if (m[0]) begin
       acc = acc;
       n[(i+1)%4][2-j] = t[(i+1)%4][(j+1)%3];
       n[0][j].v = x[(i+1)%4];
      end
      n[ri][ci%3].v[5:0] = t[ri][ci%3].v;
     end
    end
    else begin
     if (en[i]) continue;
     if (t[0][0].k) begin
      if (en[3]) begin
       n[ri][2-j].k = (1 - x[1]);
      end
     end
     else begin
      if (|acc) begin
       n[(i+1)%4][ci%3].v[4:0] = t[0][2-j].f;
       n[3-i][j] = '{v: t[ri][2].k, f: n[i][(j+1)%3].k, k: x[3] != n[0][ci%3].k};
      end
      else begin
       n[(i+1)%4][ci%3].v = n[ri][ci%3].f;
       n[3-i][2-j] = '{v: (t[(i+1)%4][(j+1)%3].v + (t[ri][(j+1)%3].v ^ 56)), f: 6, k: i == 0};
      end
     end
     if (i == ri) begin
      if (en[ri]) begin
       n[ri][ci%3] = '{v: 50, f: x[ri], k: en[i]};
       acc = t[3-i][2-j].k;
      end
      n[3-i][0].k = n[2][j].f;
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[(i+1)%4][2] = t[0][ci%3];
    if (m[0]) continue;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
