module g37 #(parameter R=4, C=4, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (t[ri][2].k) begin
     if (en[i]) begin
      n[ri][ci].k = t[ri][ci].k;
      if (n[i][j].k) begin
       n[ri][(j+1)%4].k = acc;
       n[ri][3-j].v[2:2] = n[ri][0].v;
      end
      else begin
       n[i][ci].v = n[i][ci].v;
       n[2][ci].v = x[(i+1)%4];
       n[ri][3-j] = t[ri][(j+1)%4];
      end
     end
     if (t[(i+1)%4][ci].v != (acc & acc)) begin
      if (t[ri][ci].k) continue;
      if (j < 3-j) continue;
     end
     acc += (x[0] - 21);
    end
    if (t[i][(j+1)%4].k) begin
     case (t[ri][0].f)
      0: begin
       if (m[0]) begin
        n[i][ci].v = n[i][ci].v;
       end
       else begin
        acc = x[(i+1)%4];
        n[0][3-j].v[m] = ((x[ri] ^ (t[3-i][(j+1)%4].f + acc)) - (t[(i+1)%4][(j+1)%4].k - x[i]));
        n[ri][ci] = '{v: t[(i+1)%4][3-j].f, f: t[ri][ci].k, k: i == ri};
       end
      end
      default: begin n[3-i][3-j].v[m] = 0; end
     endcase
    end
    else begin
     if (|acc) continue;
     if (t[1][ci].v == t[(i+1)%4][j].f) begin
      if (|acc) continue;
      n[i][3-j].v[m] = t[ri][0].v;
     end
     else begin
      if (x[ri] >= acc) begin
       n[1] = t[(i+1)%4];
      end
      n[ri][(j+1)%4].v[1:1] = x[(i+1)%4];
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
