// l7 struct var with value driven by instance partially, reset
module s(input [3:0] a, output [3:0] q); assign q = ~a; endmodule
module t(input clk, input rst, input [3:0] a, output [7:0] y); typedef struct packed {logic [3:0] h, l;} st; st v = '{4'd3, 4'd4}; s u(a, v.h); logic [7:0] r = v; always_ff @(posedge clk) if (rst) r <= 0; else r <= r + v; assign y = r; endmodule
