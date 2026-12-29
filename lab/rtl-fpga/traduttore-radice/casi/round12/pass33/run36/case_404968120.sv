//C clk=2
module lcase_404968120 #(parameter logic [3:0] D = 3)(input clk, input [3:0] a, input wire [3:0] p0 = D, input logic [3:0] p1 = '0, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 always_latch if ((|p0)) y0 = {p1, a};
 initial y1 = 4'd3; always @(posedge clk) y1 <= y1 + (a[0] ? p0 : p1);
 always @(posedge clk or posedge p1[0]) if (p1[0]) y2 <= 0; else y2 <= a;
endmodule
module mcase_404968120 #(parameter logic [3:0] D = 5)(input clk, input [3:0] a, input logic [3:0] x = D, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 logic [3:0] w; assign w = x; lcase_404968120 #(~D) u(.clk, .a, .p0(x), .y0, .y1, .y2);
endmodule
module case_404968120(input clk, input [3:0] a, input [3:0] d, output [3:0] o0_0, output [3:0] o0_1, output [3:0] o0_2, output [3:0] o1_0, output [3:0] o1_1, output [3:0] o1_2, output [3:0] o2_0, output [3:0] o2_1, output [3:0] o2_2);
 lcase_404968120 #(1) u0(.clk, .a, .p0(d), .p1('0), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_404968120 #(2) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
 mcase_404968120 #('1) u2(.clk, .a, .x(4'd0), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
