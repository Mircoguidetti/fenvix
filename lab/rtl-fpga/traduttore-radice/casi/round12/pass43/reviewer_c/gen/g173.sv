module g173 #(parameter R=3, C=3, W=16)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (4 != (x[ri%3] ^ acc)) begin
     if (m[0]) begin
      if (en[1]) begin
       n[2-i][1].k = n[1][(j+1)%3].k;
      end
      else begin
       n[1][ci%3] = t[ri%3][2-j];
       n[1][0].f = t[ri%3][ci%3].f;
       acc += t[2][ci%3].k;
      end
     end
     else begin
      n[2-i][ci%3].v = x[ri%3];
      n[i][ci%3].v[9:1] = t[ri%3][ci%3].v;
     end
    end
    acc = (t[(i+1)%3][(j+1)%3].f & t[0][ci%3].v);
    case (n[0][ci%3].f)
     0: begin
      n[ri%3][(j+1)%3].v = (((t[i][1].v | x[2-i]) - x[2-i]) ^ (n[ri%3][2-j].f | n[i][0].k));
      case (ci)
       0: begin
        n[(i+1)%3][ci%3].v = (n[2-i][(j+1)%3].k & t[(i+1)%3][j].f);
       end
       default: ;
      endcase
     end
     default: begin acc += t[(i+1)%3][1].f; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
