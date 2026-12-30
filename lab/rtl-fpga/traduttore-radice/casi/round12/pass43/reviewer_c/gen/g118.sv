module g118 #(parameter R=4, C=4, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    acc = (t[(i+1)%4][1].k & acc);
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (m)
     0: begin
      acc = n[2][(j+1)%4].v;
     end
     1: begin
      case (t[(i+1)%4][3-j].f)
       0: begin
        if (n[ri][(j+1)%4].k) begin
         acc += (n[ri][j].v | t[3-i][3-j].f);
        end
        else begin
         n[(i+1)%4][ci].f = 0;
        end
       end
       default: begin n[ri][j].f = t[3-i][3-j].v; end
      endcase
     end
     default: begin n[ri][ci] = '{v: 49, f: 5, k: t[i][(j+1)%4].k != x[3-i]}; end
    endcase
    n[ri][3-j].v[m] = t[i][ci].f;
    if (m[0]) begin
     acc = 57;
    end
    else begin
     n[ri][2].v = x[ri];
     if (en[2]) begin
      case (m)
       0: begin
        n[(i+1)%4][ci].k = acc;
        acc = 1;
        n[3-i][(j+1)%4].f = t[i][3-j].f;
       end
       1: begin
        n[i][(j+1)%4].v[3:3] = t[3-i][3-j].f;
        n[i][(j+1)%4] = '{v: acc, f: n[3-i][3-j].f, k: i == 1};
       end
       2: begin
        n[0][j] = n[ri][3];
       end
       default: ;
      endcase
      n[3-i][0] = '{v: x[ri], f: (t[2][3].f - acc), k: j < ci};
      if (i == 3-i) break;
     end
     else begin
      case (ci)
       0: begin
        acc = n[ri][ci].k;
        n[i][j].f = x[(i+1)%4];
        n[ri][1].k = t[3-i][(j+1)%4].f;
       end
       default: ;
      endcase
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
