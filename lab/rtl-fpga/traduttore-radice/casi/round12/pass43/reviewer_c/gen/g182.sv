module g182 #(parameter R=3, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = x[0];
  for (int j=0;j<C;j++) begin
   for (int i=0;i<R;i++) begin
    case (t[ri%3][2].f)
     0: begin
      n[ri%3][ci%3].v = t[ri%3][ci%3].k;
     end
     1: begin
      case (n[(i+1)%3][2].f)
       0: begin
        if (m[0]) begin
         n[(i+1)%3][0].v = (x[1] - x[2-i]);
         n[ri%3][0].v = x[(i+1)%3];
         acc = acc;
        end
        if (n[2-i][ci%3].k) begin
         n[(i+1)%3][(j+1)%3].v[6:2] = (x[2-i] | 1);
         n[2-i][2-j].k = t[0][ci%3].f;
         acc = ((3 & n[ri%3][ci%3].f) & n[2-i][0].f);
        end
        else begin
         n[ri%3][ci%3].v = n[ri%3][2-j].k;
         n[i][0].v[2:1] = x[2-i];
        end
        if (en[ri%3]) begin
         n[(i+1)%3][2-j].v[3:2] = t[2][ci%3].f;
         n[(i+1)%3][ci%3].v[4:3] = t[0][(j+1)%3].k;
         n[2-i][j].f = acc;
        end
       end
       default: ;
      endcase
      n[(i+1)%3][2-j].k = x[2-i];
      case (ci)
       0: begin
        case (m)
         0: begin
          n[i][2-j].f = t[i][(j+1)%3].v;
          n[1][1].v = t[1][ci%3].k;
          n[ri%3][2].k = x[ri%3];
         end
         default: begin n[ri%3][1].v = t[i][2-j].f; end
        endcase
        if (m[0]) begin
         n[ri%3][(j+1)%3] = t[ri%3][j];
        end
       end
       1: begin
        if (2 == t[1][ci%3].v) continue;
        n[ri%3][ci%3].f = 4;
       end
       default: ;
      endcase
     end
     default: ;
    endcase
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (t[i][ci%3].k) begin
     if (|acc) begin
      if (|acc) begin
       acc += 58;
       n[ri%3][ci%3].k = (x[ri%3] - x[2-i]);
       n[2-i][2].f = acc;
      end
     end
    end
    if (j < (j+1)%3) begin
     if (i == (i+1)%3) begin
      n[i][(j+1)%3].f = t[ri%3][ci%3].k;
      n[ri%3][ci%3].k = (t[i][j].v & x[(i+1)%3]);
     end
     if (j < 0) begin
      if (en[i]) begin
       n[(i+1)%3][(j+1)%3].k = ((x[ri%3] + x[ri%3]) - t[i][ci%3].f);
      end
      case (t[ri%3][1].f)
       0: begin
        n[2-i][(j+1)%3].f = x[i];
        n[2][2].f = n[ri%3][ci%3].k;
       end
       1: begin
        acc = t[2-i][ci%3].v;
        n[2-i][2-j].v = x[2];
       end
       2: begin
        n[ri%3][(j+1)%3].k = n[2-i][2-j].k;
       end
       default: ;
      endcase
     end
     else begin
      if (j < (j+1)%3) begin
       n[2][ci%3].v[4:0] = (x[ri%3] & n[i][2-j].f);
       n[(i+1)%3][ci%3].v = x[(i+1)%3];
      end
      else begin
       n[2][ci%3].v = t[2-i][ci%3].v;
      end
      if (m[0]) continue;
     end
    end
    if (en[(i+1)%3]) begin
     if (i == 2-i) begin
      if (i == ri%3) begin
       n[(i+1)%3][ci%3].v[3:3] = 0;
      end
     end
    end
    else begin
     n[ri%3][2-j].v[m] = acc;
     n[2-i][ci%3].k = (t[ri%3][2-j].f ^ n[(i+1)%3][(j+1)%3].k);
     if (i == (i+1)%3) begin
      if (t[ri%3][j].v != x[2-i]) begin
       n[(i+1)%3][(j+1)%3].f = n[(i+1)%3][2-j].f;
      end
      else begin
       n[ri%3][(j+1)%3].v[3:1] = x[2];
       n[ri%3][2].v[6:4] = 0;
      end
     end
     else begin
      n[i][ci%3] = t[ri%3][ci%3];
      if ((n[2-i][2-j].v ^ (acc + n[2][2-j].f)) < t[i][(j+1)%3].f) begin
       acc += t[2-i][ci%3].v;
      end
      else begin
       n[2-i][(j+1)%3].v[6:2] = acc;
       n[1][ci%3].v[m] = x[2-i];
       n[(i+1)%3][j].f = (n[ri%3][ci%3].v + 6);
      end
     end
    end
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
