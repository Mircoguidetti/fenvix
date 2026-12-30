module g0 #(parameter R=3, C=3, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (x[ri%3] == t[ri%3][ci%3].v) continue;
    n[2-i][ci%3] = '{v: t[ri%3][ci%3].f, f: x[2-i], k: t[i][2].k};
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     n[(i+1)%3][(j+1)%3].v = (t[i][ci%3].k | t[i][2-j].k);
     case (ci)
      0: begin
       if (i == ri%3) begin
        n[i][ci%3].f = x[ri%3];
       end
      end
      1: begin
       if (|acc) continue;
      end
      default: ;
     endcase
    end
    if (i == 2-i) begin
     if (m[0]) begin
      if (|acc) break;
      n[ri%3][2-j].v[m] = (t[ri%3][2-j].k ^ n[ri%3][j].v);
      case (m)
       0: begin
        acc = (n[(i+1)%3][j].k | t[ri%3][ci%3].v);
        n[i][2-j].f = t[i][j].v;
        n[2-i][2].k = n[ri%3][(j+1)%3].k;
       end
       default: begin n[2][(j+1)%3].v = x[ri%3]; end
      endcase
     end
     if (m[0]) begin
      n[ri%3][2-j] = t[ri%3][(j+1)%3];
      acc += t[ri%3][1].k;
     end
    end
    n[2-i][(j+1)%3].v[m] = t[ri%3][2].f;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
