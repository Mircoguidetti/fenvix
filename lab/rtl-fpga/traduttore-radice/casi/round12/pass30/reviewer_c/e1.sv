module lf(input clk, input [3:0] a, input wire [3:0] p0 = '0, input wire [3:0] p1 = '1, output logic [3:0] y0, output logic [3:0] y2);
 always_ff @(posedge clk) if (|p1) y0 <= a;
 initial y2 = p0;
endmodule
module mf(input clk, input [3:0] a, input logic [3:0] x = '1, output logic [3:0] y0, output logic [3:0] y2);
 logic [3:0] w; assign w = x; lf u(.clk, .a, .p0(x), .p1(w), .y0, .y2);
endmodule
module e1(input clk, input [3:0] a, output [3:0] o0, o1, z0, z1);
 mf u(.clk, .a, .x(4'd4), .y0(o0), .y2(z0)); mf v(.clk, .a, .y0(o1), .y2(z1));
endmodule
