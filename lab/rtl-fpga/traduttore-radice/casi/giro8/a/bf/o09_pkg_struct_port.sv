package p; typedef struct packed { logic v; logic [3:0] d; } r_t; endpackage
module cs(input clk, input p::r_t i, output p::r_t o); always_ff @(posedge clk) o <= i; endmodule
module o09_pkg_struct_port(input clk, input p::r_t a, output p::r_t q); cs u(clk, a, q); endmodule
