//TOP top
typedef struct packed {logic v; logic [2:0] id;} s_t;
module top(input [0:0] r, input [1:0] j, input [2:0] a, output logic [23:0] g, h);
  s_t [1:0][2:0] v;                                     // valid bits of three ways in two sets
  always_comb begin v = '0; v[r][j].v = a[0]; g = v; end
  always_comb begin h = '0; if (j < 3) h[r * 12 + j * 4 + 3] = a[0]; end
endmodule
