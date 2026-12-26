//C clk=2
module lcase_1800060102 #(parameter logic [0:0] D = 3)(input clk, input [3:0] a, input logic [0:0] p0 = D, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 always @(posedge p0[0]) y0 <= (a[0] ? p0 : p0);
 initial y1 = p0;
 always @(posedge clk or posedge p0[0]) if (p0[0]) y2 <= 0; else y2 <= a;
endmodule
module mcase_1800060102 #(parameter logic [0:0] D = 5)(input clk, input [3:0] a, input logic [0:0] x = 1'd1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 logic [0:0] w; assign w = x; lcase_1800060102 #(1) u(.clk, .a, .p0(w), .y0, .y1, .y2);
endmodule
module case_1800060102(input clk, input [3:0] a, input [0:0] d, output [0:0] o0_0, output [0:0] o0_1, output [0:0] o0_2, output [0:0] o1_0, output [0:0] o1_1, output [0:0] o1_2);
 lcase_1800060102 #('1) u0(.clk, .a, .p0('0), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_1800060102 #(1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
