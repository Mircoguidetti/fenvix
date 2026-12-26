//C clk=2
module lcase_1800060139 #(parameter logic [7:0] D = 3)(input clk, input [3:0] a, input logic [7:0] p0 = 8'd241, input wire [7:0] p1 = 8'd22, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2);
 initial y0 = 8'd3; always @(posedge clk) y0 <= y0 + p1 ^ p1;
 always @(posedge clk or posedge p0[0]) if (p0[0]) y1 <= 0; else y1 <= a;
 initial y2 = p0 ^ p1;
endmodule
module mcase_1800060139 #(parameter logic [7:0] D = 5)(input clk, input [3:0] a, input logic [7:0] x = D + 8'd1, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2);
 logic [7:0] w; assign w = x; lcase_1800060139 #(~D) u(.clk, .a, .p0(x), .p1(w), .y0, .y1, .y2);
endmodule
module case_1800060139(input clk, input [3:0] a, input [7:0] d, output [7:0] o0_0, output [7:0] o0_1, output [7:0] o0_2, output [7:0] o1_0, output [7:0] o1_1, output [7:0] o1_2, output [7:0] o2_0, output [7:0] o2_1, output [7:0] o2_2);
 mcase_1800060139 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_1800060139 #(1) u1(.clk, .a, .p1(d), .y0(o1_0), .y1(o1_1), .y2(o1_2));
 lcase_1800060139 #(1) u2(.clk, .a, .p0('1), .p1('0), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
