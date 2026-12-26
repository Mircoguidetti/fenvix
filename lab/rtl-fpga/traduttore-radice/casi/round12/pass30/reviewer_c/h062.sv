//C clk=2
module lcase_1800060062 #(parameter logic [0:0] D = 3)(input clk, input [3:0] a, input logic [0:0] p0 = D, input logic [0:0] p1 = '0, input wire [0:0] p2 = D + 1'd1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 initial y0 = p1;
 always_comb begin y1 = (a[0] ? p2 : p2); if ((|p0)) y1 = a; end
 assign y2 = p1;
endmodule
module mcase_1800060062 #(parameter logic [0:0] D = 5)(input clk, input [3:0] a, input logic [0:0] x = '0, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 logic [0:0] w; assign w = x; lcase_1800060062 #(1) u(.clk, .a, .p0(x), .y0, .y1, .y2);
endmodule
module case_1800060062(input clk, input [3:0] a, input [0:0] d, output [0:0] o0_0, output [0:0] o0_1, output [0:0] o0_2, output [0:0] o1_0, output [0:0] o1_1, output [0:0] o1_2, output [0:0] o2_0, output [0:0] o2_1, output [0:0] o2_2);
 mcase_1800060062 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_1800060062 #(1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
 lcase_1800060062 #(1) u2(.clk, .a, .p1('1), .p2('0), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
