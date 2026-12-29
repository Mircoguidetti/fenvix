//C clk=2
module lcase_404968147 #(parameter logic [7:0] D = 3)(input clk, input [3:0] a, input logic [7:0] p0 = 8'd67, input wire [7:0] p1 = 8'd196, input logic [7:0] p2 = '1, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2);
 always_latch if ((|p0)) y0 = p0;
 always_ff @(posedge clk) if (a[1]) y1 <= p1 + a;
 initial y2 = 8'd3; always @(posedge clk) y2 <= y2 + p0;
endmodule
module mcase_404968147 #(parameter logic [7:0] D = 5)(input clk, input [3:0] a, input logic [7:0] x = 8'd141, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2);
 logic [7:0] w; assign w = x; lcase_404968147 #(1) u(.clk, .a, .p0(x), .p1(w), .y0, .y1, .y2);
endmodule
module case_404968147(input clk, input [3:0] a, input [7:0] d, output [7:0] o0_0, output [7:0] o0_1, output [7:0] o0_2, output [7:0] o1_0, output [7:0] o1_1, output [7:0] o1_2);
 mcase_404968147 #(1) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 lcase_404968147 #(1) u1(.clk, .a, .p0('1), .p1(d), .p2(d), .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
