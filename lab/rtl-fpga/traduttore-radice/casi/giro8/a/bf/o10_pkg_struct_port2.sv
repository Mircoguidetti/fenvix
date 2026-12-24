package p; typedef struct packed { logic v; logic [3:0] d; } r_t; endpackage
module o10_pkg_struct_port2(input clk, input p::r_t a, output logic [3:0] q); always_ff @(posedge clk) if (a.v) q <= a.d; endmodule
