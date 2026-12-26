//C clk=2
module lcase_1800060012 #(parameter logic [0:0] D = 3)(input clk, input [3:0] a, input logic [0:0] p0 = '1, input logic [0:0] p1 = D, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 always @(posedge clk or posedge p0[0]) if (p0[0]) y0 <= 0; else y0 <= a;
 always_latch if ((|p1)) y1 = p0;
 always @(posedge clk or posedge p1[0]) if (p1[0]) y2 <= 0; else y2 <= a;
endmodule
module mcase_1800060012 #(parameter logic [0:0] D = 5)(input clk, input [3:0] a, input logic [0:0] x = D + 1'd1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 logic [0:0] w; assign w = x; lcase_1800060012 #(D) u(.clk, .a, .p1(w), .y0, .y1, .y2);
endmodule
module case_1800060012(input clk, input [3:0] a, input [0:0] d, output [0:0] o0_0, output [0:0] o0_1, output [0:0] o0_2, output [0:0] o1_0, output [0:0] o1_1, output [0:0] o1_2);
 lcase_1800060012 #('1) u0(.clk, .a, .p1(d), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_1800060012 #(1) u1(.clk, .a, .p0('0), .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
