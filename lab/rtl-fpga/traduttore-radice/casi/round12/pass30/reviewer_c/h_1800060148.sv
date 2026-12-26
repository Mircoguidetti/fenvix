//C clk=2
module lcase_1800060148 #(parameter logic [69:0] D = 3)(input clk, input [3:0] a, input wire [69:0] p0 = '1, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 always @(posedge clk or posedge p0[0]) if (p0[0]) y0 <= 0; else y0 <= a;
 initial y1 = 70'd3; always @(posedge clk) y1 <= y1 + p0;
 always_latch if (p0[0]) y2 = p0;
endmodule
module mcase_1800060148 #(parameter logic [69:0] D = 5)(input clk, input [3:0] a, input logic [69:0] x = ~D, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 logic [69:0] w; assign w = x; lcase_1800060148 #(1) u(.clk, .a, .p0(x), .y0, .y1, .y2);
endmodule
module case_1800060148(input clk, input [3:0] a, input [69:0] d, output [69:0] o0_0, output [69:0] o0_1, output [69:0] o0_2, output [69:0] o1_0, output [69:0] o1_1, output [69:0] o1_2, output [69:0] o2_0, output [69:0] o2_1, output [69:0] o2_2);
 lcase_1800060148 #('1) u0(.clk, .a, .p0('1), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_1800060148 #('1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
 mcase_1800060148 #(2) u2(.clk, .a, .x(d), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
