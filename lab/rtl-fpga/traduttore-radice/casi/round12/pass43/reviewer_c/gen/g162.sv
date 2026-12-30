module g162 #(parameter R=2, C=4, W=7)(input logic clk, rst, input logic [0:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[0]) begin
     if (j < 0) begin
      n[i] = n[ri];
      case (t[ri][0].f)
       0: begin
        acc += t[ri][j].k;
       end
       1: begin
        acc += 47;
        n[1][ci].v[m] = t[ri][2].k;
       end
       default: ;
      endcase
      n[ri][ci].v[4:3] = acc;
     end
     if (i == (i+1)%2) begin
      if (t[i][3-j].k) begin
       n[0] = n[1-i];
      end
      else begin
       n[0][j].f = x[(i+1)%2];
       n[(i+1)%2][3-j].v[3:2] = t[ri][3].f;
       acc += t[1-i][ci].k;
      end
      case (t[(i+1)%2][1].f)
       0: begin
        acc += n[1-i][3].f;
        n[(i+1)%2] = n[(i+1)%2];
        n[i][ci].f = (t[1-i][ci].k ^ (n[(i+1)%2][0].f | n[1-i][j].v));
       end
       1: begin
        n[ri][j].v[4:4] = t[ri][ci].v;
        n[ri][j].v = t[ri][(j+1)%4].f;
        n[(i+1)%2][ci].k = n[ri][3].k;
       end
       2: begin
        n[(i+1)%2][ci].k = t[(i+1)%2][(j+1)%4].v;
        n[ri][ci].k = x[ri];
        n[1-i][j].v[2:1] = t[1-i][ci].v;
       end
       default: begin n[1-i][ci].v = (t[0][j].f & t[(i+1)%2][(j+1)%4].f); end
      endcase
      n[ri] = t[ri];
     end
     else begin
      if (n[ri][j].k) break;
      if (|acc) begin
       n[1][ci].k = (t[ri][(j+1)%4].k - (t[i][3].f ^ t[1-i][ci].f));
       n[1-i][0].v = t[i][(j+1)%4].v;
       acc = n[1-i][3].v;
      end
      if (n[ri][j].k) begin
       acc += t[i][ci].f;
       acc = x[i];
      end
      else begin
       n[ri][3].v[m] = t[ri][1].v;
       acc += n[ri][2].f;
       acc = t[ri][j].f;
      end
     end
    end
    if (i == 1) break;
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) begin
     n[0][ci].v[m] = (n[ri][ci].v | (n[1-i][ci].v & t[i][j].f));
     n[ri][3-j].v[m] = acc;
     n[i][ci].v[m] = t[ri][(j+1)%4].f;
    end
    case (t[1-i][2].f)
     0: begin
      if (t[(i+1)%2][3-j].k) begin
       n[ri][ci].v[m] = t[ri][ci].f;
       if (i == 1) break;
       n[i][j].v[2:2] = (acc ^ x[(i+1)%2]);
      end
      else begin
       n[1][3-j].f = t[1][j].f;
      end
      n[1-i][j].v = t[1-i][(j+1)%4].v;
     end
     default: begin n[ri][ci].k = acc; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
