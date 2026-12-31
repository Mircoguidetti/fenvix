typedef struct packed { logic [3:0] a; struct packed { logic [3:0] b; logic [7:0] c; } s; } ns_t;
module nested_fn_struct (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic ns_t f(input ns_t x); f = x; f.s.b += 1; f.s.c[3:0] = x.a; endfunction always_ff @(posedge clk) y <= f(f(ns_t'(d)));
endmodule
