module g35 #(parameter R=4, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [C-1:0] t [R]; cell_t [C-1:0] n [R]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (j < ci%3) continue;
    case (ci)
     0: begin
      n[ri][2-j] = '{v: 6, f: n[3-i][ci%3].f, k: t[i][(j+1)%3].k};
      if (m[0]) begin
       if (|acc) begin
        n[ri][j].v[3:3] = x[i];
        n[i][1].v[2:1] = t[(i+1)%4][(j+1)%3].v;
       end
       else begin
        n[i][ci%3].f = 0;
        n[ri][ci%3].v[4:3] = (2 - x[ri]);
        n[3-i][j].v[5:4] = (acc | t[i][ci%3].k);
       end
      end
      case (t[1][(j+1)%3].f)
       0: begin
        acc += acc;
       end
       1: begin
        if (m[0]) begin
         n[ri][(j+1)%3] = '{v: acc, f: 7, k: |acc};
        end
       end
       default: ;
      endcase
     end
     default: begin n[ri][(j+1)%3].k = 1; end
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '{default: '0}; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
