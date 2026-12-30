module g110 #(parameter R=3, C=4, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (acc < ((n[2][3-j].k & n[ri%3][3-j].k) ^ t[(i+1)%3][(j+1)%4].f)) begin
     if (n[2-i][j].f >= acc) begin
      if (en[0]) begin
       n[ri%3][j] = t[1][3-j];
       n[0][(j+1)%4].k = n[ri%3][ci].v;
       n[ri%3][j].v[m] = x[ri%3];
      end
     end
     else begin
      case (m)
       0: begin
        acc += x[(i+1)%3];
       end
       1: begin
        n[2-i][(j+1)%4].f = (t[2][3-j].v ^ n[(i+1)%3][j].k);
        n[ri%3][j].f = acc;
       end
       2: begin
        n[ri%3][ci].f = n[i][1].v;
        acc = n[0][ci].k;
        n[(i+1)%3][3-j] = t[(i+1)%3][(j+1)%4];
       end
       default: begin acc = t[ri%3][j].k; end
      endcase
     end
    end
    else begin
     n[2-i][2] = n[(i+1)%3][1];
     case (t[ri%3][0].f)
      0: begin
       n[2-i][0].f = 0;
      end
      default: ;
     endcase
     n[1][3-j].v = t[2][ci].f;
    end
    n[ri%3][j].f = n[2-i][0].v;
    n[2-i][ci].k = x[2];
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    n[i][(j+1)%4] = t[i][ci];
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
