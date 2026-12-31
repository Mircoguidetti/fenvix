// clock and reset in a structure through an array of instances, a gated clock
typedef struct packed { logic clk, rst_n; } cr_t;
module leaf(input cr_t c, input logic e, input logic [3:0] d, output logic [3:0] q); logic l; always_latch if (!c.clk) l = e; wire g = c.clk & l; always_ff @(posedge g or negedge c.rst_n) if (!c.rst_n) q <= 0; else q <= d; endmodule
module c1(input logic clk, rst_n, input logic e, input logic [3:0] d, output logic [3:0] q); cr_t c; assign c = '{clk: clk, rst_n: rst_n}; leaf u(.c(c), .e(e), .d(d), .q(q)); endmodule
