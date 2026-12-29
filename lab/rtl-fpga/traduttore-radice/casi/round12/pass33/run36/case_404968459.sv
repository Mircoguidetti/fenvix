//C clk=2
module lcase_404968459 #(parameter logic [32:0] D = 3)(input clk, input [3:0] a, input logic [32:0] p0 = '0, input logic [32:0] p1 = ~D, input logic [32:0] p2 = D + 33'd1, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 always_comb begin y0 = p1 ^ p1; if ((|p1)) y0 = a; end
 always_comb begin y1 = p0 + a; if ((|p1)) y1 = a; end
 always_latch if ((|p1)) y2 = (a[0] ? p1 : p2);
endmodule
module mcase_404968459 #(parameter logic [32:0] D = 5)(input clk, input [3:0] a, input logic [32:0] x = 33'd45, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 logic [32:0] w; assign w = x; lcase_404968459 #(~D) u(.clk, .a, .p1(x), .y0, .y1, .y2);
endmodule
module case_404968459(input clk, input [3:0] a, input [32:0] d, output [32:0] o0_0, output [32:0] o0_1, output [32:0] o0_2, output [32:0] o1_0, output [32:0] o1_1, output [32:0] o1_2, output [32:0] o2_0, output [32:0] o2_1, output [32:0] o2_2);
 lcase_404968459 #(1) u0(.clk, .a, .p1(d), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_404968459 #(1) u1(.clk, .a, .x(33'd23), .y0(o1_0), .y1(o1_1), .y2(o1_2));
 mcase_404968459 #(1) u2(.clk, .a, .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
