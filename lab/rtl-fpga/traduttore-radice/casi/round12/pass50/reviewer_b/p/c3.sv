typedef struct packed { logic clk, rst_n; } cr_t;
module leaf(input cr_t c, input logic e, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge c.clk or negedge c.rst_n) if (!c.rst_n) q <= 0; else if (e) q <= d; endmodule
module c3(input logic clk, rst_n, input logic e, input logic [3:0] d, output logic [3:0] q); cr_t c; assign c = '{clk: clk, rst_n: rst_n}; leaf u(.c(c), .e(e), .d(d), .q(q)); endmodule
