module g150 #(parameter R=3, C=3, W=7)(input logic clk, rst, input logic [1:0] ri, input logic [1:0] ci, input logic [1:0] m, input logic [R-1:0] en, input logic [R-1:0][W-1:0] x, output logic [R*C*(W+4)-1:0] o, output logic [7:0] ao);
 typedef struct packed { logic [W-1:0] v; logic [2:0] f; logic k; } cell_t;
 cell_t [R-1:0][C-1:0] t; cell_t [R-1:0][C-1:0] n; logic [7:0] acc;
 always_comb begin
  n = t; acc = 0;
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    if (|acc) begin
     n[1][(j+1)%3].v = x[ri%3];
     n[i][(j+1)%3].k = (acc - 1);
     if (j < j) begin
      if (m[0]) continue;
      if (en[i]) break;
      if (|acc) begin
       n[i][ci%3].f = acc;
       n[2-i] = t[i];
       acc += n[2-i][ci%3].v;
      end
     end
    end
    else begin
     n[(i+1)%3][j] = n[i][1];
     n[i][1].v = acc;
    end
   end
  end
  for (int i=0;i<R;i++) begin
   for (int j=0;j<C;j++) begin
    case (ci)
     0: begin
      case (ci)
       0: begin
        n[i][j].k = 0;
        case (m)
         0: begin
          acc = t[(i+1)%3][(j+1)%3].k;
         end
         1: begin
          n[i][(j+1)%3].f = x[0];
          n[0][2-j].k = t[i][2].k;
          n[i][(j+1)%3] = n[ri%3][(j+1)%3];
         end
         default: ;
        endcase
        n[1][ci%3].v = x[1];
       end
       default: begin n[ri%3][2-j].f = x[ri%3]; end
      endcase
      if (|acc) begin
       case (t[i][ci%3].f)
        0: begin
         acc = t[ri%3][ci%3].k;
         n[ri%3][2-j] = t[ri%3][j];
        end
        default: begin n[ri%3][2-j].v[2:0] = n[i][(j+1)%3].v; end
       endcase
       n[2-i][(j+1)%3].f = t[ri%3][2-j].k;
       if (j < (j+1)%3) begin
        n[2][ci%3].k = t[2-i][2-j].k;
        acc += n[2-i][ci%3].v;
       end
       else begin
        n[ri%3] = t[2];
       end
      end
     end
     1: begin
      n[ri%3][1].f = t[(i+1)%3][1].v;
      n[i][2].k = n[ri%3][j].k;
     end
     default: ;
    endcase
    if (i == 0) begin
     if (n[(i+1)%3][2].k) begin
      case (m)
       0: begin
        n[ri%3][ci%3].v = x[(i+1)%3];
       end
       1: begin
        n[2][2].f = x[ri%3];
        n[ri%3][2] = t[2][ci%3];
       end
       default: begin n[1][(j+1)%3].f = x[i]; end
      endcase
      case (m)
       0: begin
        n[ri%3][2].v = 16;
       end
       1: begin
        n[0][j].f = (n[2-i][(j+1)%3].k - n[ri%3][2-j].v);
       end
       default: begin n[i][2-j].f = n[(i+1)%3][(j+1)%3].k; end
      endcase
     end
    end
    else begin
     case (t[i][j].f)
      0: begin
       n[i][2-j].v = t[(i+1)%3][0].f;
      end
      1: begin
       n[ri%3][2-j] = n[0][(j+1)%3];
       n[1][ci%3].v[4:4] = 0;
       acc = t[2-i][j].k;
      end
      default: begin acc = x[ri%3]; end
     endcase
     if (m[0]) continue;
    end
    case (t[i][ci%3].f)
     0: begin
      if (j < ci%3) begin
       n[0][ci%3].v = 35;
       n[2][ci%3] = t[ri%3][ci%3];
       if (en[ri%3]) continue;
      end
      if (en[0]) begin
       case (ci)
        0: begin
         n[1][0].f = (n[i][(j+1)%3].v ^ t[ri%3][(j+1)%3].k);
         n[(i+1)%3][(j+1)%3].k = t[2][2].k;
         n[i][ci%3] = '{v: n[ri%3][0].v, f: t[(i+1)%3][ci%3].k, k: i == ri%3};
        end
        1: begin
         n[i][j] = t[2-i][(j+1)%3];
         n[2-i][j].v[m] = acc;
         acc += acc;
        end
        default: ;
       endcase
       n[(i+1)%3][ci%3].v = x[i];
      end
     end
     1: begin
      case (ci)
       0: begin
        n[1][(j+1)%3] = '{v: t[1][ci%3].v, f: 4, k: en[0]};
        n[0][j].v = t[(i+1)%3][ci%3].k;
        n[2][j].v[m] = ((n[(i+1)%3][2-j].f & ((t[1][j].k - t[2-i][2].f) + 0)) + t[2-i][ci%3].f);
       end
       default: ;
      endcase
      case (m)
       0: begin
        n[0][0].v = n[2-i][ci%3].k;
        if (t[ri%3][ci%3].k) begin
         n[ri%3][(j+1)%3].f = x[ri%3];
         n[2][ci%3] = t[i][j];
         n[ri%3] = n[i];
        end
        case (m)
         0: begin
          n[2-i][ci%3].v[3:0] = n[ri%3][(j+1)%3].f;
          n[ri%3][2].k = x[ri%3];
          n[ri%3][j].v[6:3] = t[1][(j+1)%3].k;
         end
         default: ;
        endcase
       end
       1: begin
        case (ci)
         0: begin
          n[ri%3][j].k = 0;
          n[ri%3][0].k = (acc ^ t[0][ci%3].f);
         end
         1: begin
          acc += x[ri%3];
          n[i][ci%3] = t[ri%3][ci%3];
         end
         2: begin
          n[i][j] = '{v: t[2-i][2].f, f: t[i][1].f, k: i == 2-i};
         end
         default: begin acc = (x[i] & t[2-i][ci%3].k); end
        endcase
        if (j < (j+1)%3) begin
         n[(i+1)%3][ci%3].f = x[2-i];
         n[0][1].v = t[(i+1)%3][ci%3].v;
         n[ri%3][0].f = t[i][(j+1)%3].f;
        end
        else begin
         n[ri%3][ci%3] = '{v: n[ri%3][(j+1)%3].k, f: ((acc & 5) | 7), k: en[ri%3]};
        end
        if (j < j) continue;
       end
       default: begin n[(i+1)%3][ci%3] = n[1][(j+1)%3]; end
      endcase
     end
     default: ;
    endcase
   end
  end
  ao = acc;
 end
 always_ff @(posedge clk) if (rst) begin t <= '0; end else t <= n;
 for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*(W+4) +: W+4] = t[a][b];
endmodule
