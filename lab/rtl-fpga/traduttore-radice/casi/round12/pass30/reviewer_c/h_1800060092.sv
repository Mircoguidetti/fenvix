//C clk=2
module lcase_1800060092 #(parameter logic [69:0] D = 3)(input clk, input [3:0] a, input wire [69:0] p0 = ~D, input logic [69:0] p1 = '0, input logic [69:0] p2 = 70'd179, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 initial y0 = p0;
 initial y1 = 70'd3; always @(posedge clk) y1 <= y1 + p2 + a;
 always_latch if (a[1]) y2 = {p1, a};
endmodule
module mcase_1800060092 #(parameter logic [69:0] D = 5)(input clk, input [3:0] a, input logic [69:0] x = D, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 logic [69:0] w; assign w = x; lcase_1800060092 #(1) u(.clk, .a, .p1(x), .y0, .y1, .y2);
endmodule
module case_1800060092(input clk, input [3:0] a, input [69:0] d, output [69:0] o0_0, output [69:0] o0_1, output [69:0] o0_2, output [69:0] o1_0, output [69:0] o1_1, output [69:0] o1_2);
 lcase_1800060092 #(1) u0(.clk, .a, .p1('0), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_1800060092 #(2) u1(.clk, .a, .p0('1), .p1('1), .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
