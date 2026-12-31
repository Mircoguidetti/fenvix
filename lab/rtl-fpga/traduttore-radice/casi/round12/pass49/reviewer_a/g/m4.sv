//TOP top
typedef struct packed {logic [2:0][3:0] w; logic [1:0] t;} q_t;
module top(input [0:0] r, input [1:0] j, input [1:0] i, input [3:0] a, output logic [27:0] g, h);
  q_t [1:0] m; always_comb begin m = '0; m[r].w[j][i] = a[0]; g = m; end
  always_comb begin h = '0; if (j < 3) h[r*14 + 2 + j*4 + i] = a[0]; end
endmodule
