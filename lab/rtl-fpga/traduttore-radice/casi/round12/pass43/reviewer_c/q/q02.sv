function automatic logic [7:0] dollar_unit(input logic [7:0] x); return x ^ 8'h3c; endfunction
typedef struct packed { logic [3:0] hi, lo; } nib_t; parameter int GP = 5;
module q02(input clk, input nib_t a, output nib_t b, output logic [7:0] c); inner u(a, b); always_ff @(posedge clk) c <= dollar_unit(a) + 8'(GP); endmodule
module inner(input nib_t i, output nib_t o); assign o = '{hi: i.lo, lo: i.hi}; endmodule
