package pf; typedef struct packed { logic [7:0] lo, hi; } r_t; function automatic r_t swp(r_t x, input logic c); r_t y; y = x; if (c) begin y.lo = x.hi; y.hi = x.lo; end return y; endfunction endpackage
module st_func(input clk, input [15:0] d, input c, output logic [15:0] o, output [7:0] h);
  import pf::*; r_t s; always_ff @(posedge clk) s <= swp(d, c); assign o = swp(s, ~c); assign h = swp(s, c).hi;
endmodule
