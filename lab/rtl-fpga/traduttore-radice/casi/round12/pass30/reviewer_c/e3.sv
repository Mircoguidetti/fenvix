module lf(input clk, input [3:0] a, input wire p1 = 1'b0, output logic [3:0] y0);
 always_ff @(posedge clk) if (p1) y0 <= a;
endmodule
module mf(input clk, input [3:0] a, input logic x = 1'b1, output logic [3:0] y0);
 wire w; assign w = x; lf u(.clk, .a, .p1(w), .y0);
endmodule
module e3(input clk, input [3:0] a, output [3:0] o0); mf v(.clk, .a, .y0(o0)); endmodule
