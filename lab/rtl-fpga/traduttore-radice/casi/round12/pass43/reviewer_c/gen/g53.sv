module g53 #(parameter R=4, C=2, W=12)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = (t[1][(j+1)%2].v ^ t[ri][j].k);
    n[3][(j+1)%2].k = acc;
    case (m)
     0: begin
      n[0][ci] = t[(i+1)%4][0];
     end
     default: begin n[ri] = n[(i+1)%4]; end
    endcase
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < j) begin
     if (t[i][(j+1)%2].k) begin
      if (|acc) begin
       acc = n[(i+1)%4][1-j].v;
       n[i][(j+1)%2].k = t[3-i][(j+1)%2].k;
      end
      n[ri][(j+1)%2].v[m] = ((t[3][ci].v | (x[ri] | 0)) - (t[ri][j].f & t[ri][j].f));
      if (j < ci) begin
       n[0][ci].v = (x[0] - (t[0][1-j].k ^ t[(i+1)%4][j].k));
       n[i][1-j].v = t[3-i][0].k;
      end
     end
     else begin
      if (i == ri) begin
       n[(i+1)%4][(j+1)%2] = t[3-i][1-j];
      end
      else begin
       n[i][ci].v = n[2][1].f;
      end
     end
     if (|acc) begin
      if (t[3][(j+1)%2].k) begin
       acc = 8;
       n[i][1-j].f = x[3];
      end
      else begin
       acc = 11;
       n[1][(j+1)%2] = n[3-i][0];
      end
     end
     if (i == 3-i) begin
      if (n[0][1-j].v == (x[3-i] + t[i][1-j].v)) begin
       n[i][(j+1)%2].v[m] = t[3-i][1-j].k;
       n[i][1-j].v[8:0] = acc;
      end
      if (t[ri][1-j].v == (13 | ((n[0][1].v - ((acc & x[3-i]) - (x[ri] ^ x[2]))) | t[ri][0].f))) begin
       acc += (n[ri][j].k | t[3-i][ci].v);
       n[(i+1)%4][0].k = 1;
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
