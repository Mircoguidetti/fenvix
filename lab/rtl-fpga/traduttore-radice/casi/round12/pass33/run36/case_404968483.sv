//C clk=2
module lcase_404968483 #(parameter logic [3:0] D = 3)(input clk, input [3:0] a, input wire [3:0] p0 = 4'd15, input logic [3:0] p1 = ~D, input logic [3:0] p2 = 4'd5, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 always @(posedge p2[0]) y0 <= p1;
 assign y1 = p2;
 assign y2 = p1 ^ p0;
endmodule
module mcase_404968483 #(parameter logic [3:0] D = 5)(input clk, input [3:0] a, input logic [3:0] x = ~D, output logic [3:0] y0, output logic [3:0] y1, output logic [3:0] y2);
 logic [3:0] w; assign w = x; lcase_404968483 #(D) u(.clk, .a, .p0(x), .y0, .y1, .y2);
endmodule
module case_404968483(input clk, input [3:0] a, input [3:0] d, output [3:0] o0_0, output [3:0] o0_1, output [3:0] o0_2);
 mcase_404968483 #(2) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
endmodule
