module g153 #(parameter R=3, C=2, W=4)(input logic clk, rst, input logic [1:0] ri, input logic [0:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t t [R][C]; cell_t n [R][C]; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    if (|acc) continue;
    if (m[0]) begin
     if (|acc) continue;
     case (ci)
      0: begin
       if (|acc) begin
        n[ri%3][ci] = n[ri%3][ci];
        n[i][(j+1)%2].f = t[2-i][ci].k;
       end
       else begin
        n[ri%3][(j+1)%2].v[2:2] = x[2-i];
        n[ri%3][1-j].v = 0;
        n[ri%3][0].f = (x[2-i] + (t[ri%3][1-j].v + t[ri%3][ci].k));
       end
       n[2-i][ci].k = t[(i+1)%3][ci].k;
      end
      default: ;
     endcase
     if (j < 1-j) begin
      if (t[0][1-j].k) continue;
     end
    end
   end
  end
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (m)
     0: begin
      case (t[(i+1)%3][j].f)
       0: begin
        if (x[ri%3] == 10) begin
         n[i][(j+1)%2] = '{v: n[ri%3][ci].f, f: 1, k: |acc};
         n[ri%3][1].f = (t[(i+1)%3][(j+1)%2].v ^ n[(i+1)%3][ci].k);
         n[ri%3][ci].v = t[i][1-j].f;
        end
        n[ri%3][j].v = t[ri%3][1-j].v;
        case (m)
         0: begin
          n[2-i][1].v = t[2-i][(j+1)%2].k;
          n[i][1].k = t[1][1-j].f;
          n[ri%3][(j+1)%2] = '{v: x[(i+1)%3], f: ((x[ri%3] & 7) ^ t[ri%3][ci].f), k: j < (j+1)%2};
         end
         1: begin
          acc = n[ri%3][1-j].k;
          acc = (x[ri%3] ^ acc);
         end
         2: begin
          n[(i+1)%3][ci].f = n[ri%3][1-j].k;
         end
         default: ;
        endcase
       end
       1: begin
        if (t[(i+1)%3][j].k) begin
         acc = (((t[2-i][j].f | acc) - n[0][ci].k) + t[2-i][1-j].f);
         n[ri%3][ci] = '{v: t[ri%3][ci].k, f: t[ri%3][ci].f, k: en[2]};
        end
        n[ri%3][1-j].f = x[ri%3];
        if (i == i) begin
         n[ri%3][ci] = t[(i+1)%3][j];
        end
        else begin
         n[ri%3][(j+1)%2].v = acc;
        end
       end
       2: begin
        if (j < ci) begin
         n[ri%3][ci].k = t[ri%3][(j+1)%2].k;
        end
        else begin
         n[i][ci] = t[ri%3][(j+1)%2];
         n[2-i][1].v[1:0] = (n[(i+1)%3][j].k | t[ri%3][0].k);
        end
       end
       default: begin n[2-i][j].v[m] = t[2][ci].v; end
      endcase
      n[i][(j+1)%2] = '{v: (t[(i+1)%3][ci].f ^ n[2][ci].k), f: (t[0][ci].f & ((t[1][ci].v ^ x[ri%3]) & n[2-i][j].f)), k: m[0]};
     end
     default: ;
    endcase
    n[0][1-j] = '{v: (t[ri%3][1].f - (t[2-i][1].k ^ acc)), f: t[1][ci].v, k: i == ri%3};
    n[2][(j+1)%2].f = n[ri%3][j].k;
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin for (int a=0;a<R;a++) for (int b=0;b<C;b++) t[a][b] <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
