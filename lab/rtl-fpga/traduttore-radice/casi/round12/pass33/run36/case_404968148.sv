//C clk=2
module lcase_404968148 #(parameter logic [32:0] D = 3)(input clk, input [3:0] a, input wire [32:0] p0 = 33'd356, input wire [32:0] p1 = ~D, input wire [32:0] p2 = 33'd189, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 always @(posedge p2[0]) y0 <= p1;
 always @(posedge p1[0]) y1 <= p1;
 assign y2 = (a[0] ? p1 : p2);
endmodule
module mcase_404968148 #(parameter logic [32:0] D = 5)(input clk, input [3:0] a, input logic [32:0] x = ~D, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 logic [32:0] w; assign w = x; lcase_404968148 #(1) u(.clk, .a, .p0(w), .p2(x), .y0, .y1, .y2);
endmodule
module case_404968148(input clk, input [3:0] a, input [32:0] d, output [32:0] o0_0, output [32:0] o0_1, output [32:0] o0_2, output [32:0] o1_0, output [32:0] o1_1, output [32:0] o1_2);
 mcase_404968148 #(1) u0(.clk, .a, .x(d), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_404968148 #(1) u1(.clk, .a, .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
