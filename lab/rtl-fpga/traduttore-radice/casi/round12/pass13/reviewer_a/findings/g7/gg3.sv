module gg3_m(input logic clk, input logic [7:0] d); logic [7:0] c; always_ff @(posedge clk) c <= c + d; endmodule
module gg3_t(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
bind gg3_t gg3_m m(.clk(clk), .d(q));
module gg3(input clk, input [7:0] a, output [7:0] y, z); gg3_t u(clk, a, y); assign z = u.m.c; endmodule
