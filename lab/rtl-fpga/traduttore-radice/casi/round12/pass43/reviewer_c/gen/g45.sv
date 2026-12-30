module g45 #(parameter R=3, C=3, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[2-i][ci%3].k) begin
     if (n[ri%3][(j+1)%3].k) continue;
    end
    else begin
     if (m[0]) begin
      if (en[2-i]) break;
     end
     if (t[i][2-j].k) break;
     if (m[0]) begin
      if (|acc) begin
       acc = n[(i+1)%3][j].f;
       n[2-i][0] = t[(i+1)%3][2];
       n[ri%3][j].v[m] = 1;
      end
      else begin
       n[0][j] = t[ri%3][ci%3];
      end
      n[2-i][ci%3].k = x[(i+1)%3];
      if (en[ri%3]) begin
       n[(i+1)%3][j].v = 50;
       n[ri%3][ci%3].f = ((4 | acc) | n[2-i][ci%3].k);
      end
     end
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    acc = acc;
    if (j < ci%3) begin
     if (j < j) begin
      if (en[i]) continue;
     end
     else begin
      if (((((t[ri%3][ci%3].v | x[(i+1)%3]) | t[i][(j+1)%3].f) | t[ri%3][ci%3].v) + x[2]) < (x[ri%3] ^ (acc ^ 8))) begin
       n[(i+1)%3][ci%3] = t[1][2-j];
       n[i][j].f = t[2-i][ci%3].f;
       n[i][2-j].v = x[(i+1)%3];
      end
      case (ci)
       0: begin
        n[2-i][ci%3].v[6:6] = ((t[(i+1)%3][ci%3].k | t[ri%3][2-j].v) + t[ri%3][ci%3].v);
       end
       default: begin n[i][ci%3].f = x[(i+1)%3]; end
      endcase
     end
     acc = t[1][(j+1)%3].k;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
