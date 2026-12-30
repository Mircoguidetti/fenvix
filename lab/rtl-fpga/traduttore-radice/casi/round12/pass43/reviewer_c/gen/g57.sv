module g57 #(parameter R=2, C=3, W=16)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (i == i) continue;
    acc = 62;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < (j+1)%3) begin
     if (en[ri]) begin
      if (x[(i+1)%2] >= t[i][2].v) begin
       n[1][j].k = x[1-i];
       n[1-i][ci%3].k = t[(i+1)%2][ci%3].f;
      end
     end
     else begin
      n[(i+1)%2][ci%3] = n[i][2-j];
     end
     n[ri][ci%3].k = n[ri][j].v;
    end
    else begin
     if (|acc) begin
      if (j < (j+1)%3) begin
       n[(i+1)%2][j].v = acc;
       acc = acc;
      end
     end
     else begin
      n[(i+1)%2][ci%3].f = n[ri][j].f;
      if (i == i) break;
      n[i] = n[ri];
     end
     n[i][j].f = acc;
     case (t[0][j].f)
      0: begin
       if (t[(i+1)%2][j].k != (n[0][(j+1)%3].k - acc)) begin
        acc += 35;
       end
       if (|acc) begin
        n[(i+1)%2][0].k = n[1-i][(j+1)%3].v;
       end
       else begin
        n[ri][2-j].v[8:3] = acc;
        n[ri][ci%3].v = x[0];
        n[1-i][j].k = t[1-i][ci%3].f;
       end
      end
      default: begin n[ri][2-j].v = 42; end
     endcase
    end
    n[1-i][j] = '{v: x[ri], f: 2, k: m[0]};
    n[ri][(j+1)%3] = '{v: 52, f: t[ri][2-j].k, k: j < j};
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
