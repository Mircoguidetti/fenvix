//C clk=2
module lcase_1800060007 #(parameter logic [3:0] D = 3)(input clk, input [3:0] a, input wire [3:0] p0 = '0, input wire [3:0] p1 = '1, input logic [3:0] p2 = D, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 always_ff @(posedge clk) if ((|p1)) y0 <= p2 + a;
 always @(posedge p1[0]) y1 <= p2 ^ p2;
 initial y2 = p0;
endmodule
module mcase_1800060007 #(parameter logic [3:0] D = 5)(input clk, input [3:0] a, input logic [3:0] x = '1, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 logic [3:0] w; assign w = x; lcase_1800060007 #(~D) u(.clk, .a, .p0(x), .p1(w), .y0, .y1, .y2);
endmodule
module case_1800060007(input clk, input [3:0] a, input [3:0] d, output [3:0] o0_0, output [3:0] o0_1, output [3:0] o0_2, output [3:0] o1_0, output [3:0] o1_1, output [3:0] o1_2);
 mcase_1800060007 #(2) u0(.clk, .a, .x(4'd4), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_1800060007 #(1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
