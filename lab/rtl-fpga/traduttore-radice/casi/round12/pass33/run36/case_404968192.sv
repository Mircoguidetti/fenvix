//C clk=2
module lcase_404968192 #(parameter logic [0:0] D = 3)(input clk, input [3:0] a, input logic [0:0] p0 = 1'd1, input wire [0:0] p1 = D, input logic [0:0] p2 = D + 1'd1, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 always_latch if (a[1]) y0 = p1;
 always_ff @(posedge clk) if ((p2 == p0)) y1 <= p1 + a;
 assign y2 = p0;
endmodule
module mcase_404968192 #(parameter logic [0:0] D = 5)(input clk, input [3:0] a, input logic [0:0] x = ~D, output logic [0:0] y0, output logic [0:0] y1, output logic [0:0] y2);
 logic [0:0] w; assign w = x; lcase_404968192 #(D) u(.clk, .a, .p0(x), .p1(x), .p2(w), .y0, .y1, .y2);
endmodule
module case_404968192(input clk, input [3:0] a, input [0:0] d, output [0:0] o0_0, output [0:0] o0_1, output [0:0] o0_2, output [0:0] o1_0, output [0:0] o1_1, output [0:0] o1_2, output [0:0] o2_0, output [0:0] o2_1, output [0:0] o2_2);
 mcase_404968192 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_404968192 #(2) u1(.clk, .a, .x(d), .y0(o1_0), .y1(o1_1), .y2(o1_2));
 mcase_404968192 #(1) u2(.clk, .a, .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
