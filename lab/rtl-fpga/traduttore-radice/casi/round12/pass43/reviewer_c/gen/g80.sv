module g80 #(parameter R=3, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (n[i][(j+1)%3].f == (x[0] - n[2-i][(j+1)%3].v)) begin
     if (en[2-i]) continue;
     n[i][ci%3] = t[2-i][ci%3];
     n[(i+1)%3][2].v[9:5] = x[0];
    end
    else begin
     if (|acc) continue;
     n[i][(j+1)%3] = n[i][(j+1)%3];
    end
    n[ri%3][ci%3].v = (acc ^ (n[1][(j+1)%3].v + t[ri%3][2-j].v));
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (en[ri%3]) begin
     case (m)
      0: begin
       if (n[i][(j+1)%3].k) begin
        n[2-i][(j+1)%3].v = n[ri%3][0].v;
        acc += n[ri%3][ci%3].v;
        acc += n[1][ci%3].v;
       end
       else begin
        acc += (t[ri%3][ci%3].f & t[1][ci%3].f);
       end
       if (en[ri%3]) break;
      end
      1: begin
       if (t[ri%3][2-j].k) begin
        n[2-i][ci%3].v[m] = t[2][(j+1)%3].v;
       end
       else begin
        n[(i+1)%3][ci%3].v[5:1] = 6;
        n[ri%3] = n[1];
       end
      end
      default: ;
     endcase
     if (((n[1][(j+1)%3].k ^ n[2-i][ci%3].k) ^ t[(i+1)%3][2-j].f) >= t[(i+1)%3][ci%3].v) break;
    end
    else begin
     n[2-i][(j+1)%3] = '{v: x[0], f: t[ri%3][(j+1)%3].v, k: en[ri%3]};
     if (i == (i+1)%3) begin
      n[ri%3][ci%3] = t[2-i][2-j];
     end
     else begin
      n[i][2].f = n[2-i][1].v;
      n[ri%3][0] = '{v: t[(i+1)%3][j].f, f: ((x[1] & 4) & 1), k: j < j};
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
