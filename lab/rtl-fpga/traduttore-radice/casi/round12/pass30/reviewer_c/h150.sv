//C clk=2
module lcase_1800060150 #(parameter logic [0:0] D = 3)(input clk, input [3:0] a, input wire [0:0] p0 = '1, input logic [0:0] p1 = D, input wire [0:0] p2 = D + 1'd1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 initial y0 = p2 ^ p0;
 always_ff @(posedge clk) if ((|p2)) y1 <= (a[0] ? p2 : p0);
 always_latch if ((p1 == p0)) y2 = p2;
endmodule
module mcase_1800060150 #(parameter logic [0:0] D = 5)(input clk, input [3:0] a, input logic [0:0] x = '1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 logic [0:0] w; assign w = x; lcase_1800060150 #(D) u(.clk, .a, .p0(x), .p1(~x), .p2(x), .y0, .y1, .y2);
endmodule
module case_1800060150(input clk, input [3:0] a, input [0:0] d, output [0:0] o0_0, output [0:0] o0_1, output [0:0] o0_2, output [0:0] o1_0, output [0:0] o1_1, output [0:0] o1_2, output [0:0] o2_0, output [0:0] o2_1, output [0:0] o2_2);
 mcase_1800060150 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_1800060150 #('1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
 lcase_1800060150 #(2) u2(.clk, .a, .p0('0), .p1('1), .p2('0), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
