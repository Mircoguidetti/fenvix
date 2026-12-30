module g13 #(parameter R=3, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      n[2-i][j] = t[ri%3][(j+1)%3];
      case (t[(i+1)%3][ci%3].f)
       0: begin
        n[ri%3][2-j].k = acc;
        if (m[0]) break;
        if (m[0]) begin
         n[(i+1)%3][(j+1)%3] = '{v: t[1][ci%3].f, f: t[ri%3][ci%3].v, k: en[ri%3]};
        end
        else begin
         n[1][ci%3] = t[(i+1)%3][0];
        end
       end
       1: begin
        case (t[(i+1)%3][2].f)
         0: begin
          n[ri%3] = n[2];
          n[ri%3][j].v[m] = t[(i+1)%3][(j+1)%3].k;
         end
         1: begin
          n[(i+1)%3][0].v[m] = 0;
         end
         default: begin n[2-i] = n[2-i]; end
        endcase
        if (m[0]) begin
         n[i][2-j].v[2:1] = x[ri%3];
        end
        n[0][ci%3].v = acc;
       end
       default: begin n[2-i][ci%3] = n[(i+1)%3][2-j]; end
      endcase
     end
     default: begin n[2-i][1].v = t[ri%3][(j+1)%3].v; end
    endcase
    if (j < 2-j) begin
     n[(i+1)%3][j].f = (t[2-i][2-j].f ^ t[ri%3][j].f);
    end
    else begin
     n[i] = n[(i+1)%3];
     acc += t[ri%3][(j+1)%3].v;
    end
    if (j < ci%3) begin
     n[2-i][2].f = t[i][j].k;
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
