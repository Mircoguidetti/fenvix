//TOP top
typedef struct packed {logic [1:0] hi; logic [2:0] lo;} e_t;
module top(input [1:0] i, input [2:0] r, input [7:0] a, output logic [5*5-1:0] g, h);
  logic [4:0][4:0] v; int k;
  always_comb begin v = '0; v[r] = a[4:0]; g = v; end
  always_comb begin h = '0; k = 32'(i); if (r < 5 && k < 5) h[r * 5 +: 5] = a[4:0]; end
endmodule
