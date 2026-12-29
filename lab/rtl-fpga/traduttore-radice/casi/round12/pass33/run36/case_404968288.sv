//C clk=2
module lcase_404968288 #(parameter logic [3:0] D = 3)(input clk, input [3:0] a, input logic [3:0] p0 = ~D, input wire [3:0] p1 = D, input logic [3:0] p2 = D + 4'd1, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 assign y0 = p0;
 always_comb begin y1 = {p2, a}; if (p1[0]) y1 = a; end
 assign y2 = {p2, a};
endmodule
module mcase_404968288 #(parameter logic [3:0] D = 5)(input clk, input [3:0] a, input logic [3:0] x = '1, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 logic [3:0] w; assign w = x; lcase_404968288 #(1) u(.clk, .a, .p0(x), .p1(x), .p2(w), .y0, .y1, .y2);
endmodule
module case_404968288(input clk, input [3:0] a, input [3:0] d, output [3:0] o0_0, output [3:0] o0_1, output [3:0] o0_2, output [3:0] o1_0, output [3:0] o1_1, output [3:0] o1_2, output [3:0] o2_0, output [3:0] o2_1, output [3:0] o2_2);
 mcase_404968288 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_404968288 #(1) u1(.clk, .a, .x(4'd5), .y0(o1_0), .y1(o1_1), .y2(o1_2));
 mcase_404968288 #(1) u2(.clk, .a, .x(4'd2), .y0(o2_0), .y1(o2_1), .y2(o2_2));
endmodule
