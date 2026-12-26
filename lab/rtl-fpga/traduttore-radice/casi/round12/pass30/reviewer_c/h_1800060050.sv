//C clk=2
module lcase_1800060050 #(parameter logic [69:0] D = 3)(input clk, input [3:0] a, input wire [69:0] p0 = ~D, input wire [69:0] p1 = ~D, input logic [69:0] p2 = 70'd469, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 always_ff @(posedge clk) if (p0[0]) y0 <= {p2, a};
 always @(posedge p1[0]) y1 <= (a[0] ? p2 : p1);
 initial y2 = p2;
endmodule
module mcase_1800060050 #(parameter logic [69:0] D = 5)(input clk, input [3:0] a, input logic [69:0] x = 70'd181, output logic [69:0] y0, output logic [69:0] y1, output logic [69:0] y2);
 logic [69:0] w; assign w = x; lcase_1800060050 #(D) u(.clk, .a, .p2(x), .y0, .y1, .y2);
endmodule
module case_1800060050(input clk, input [3:0] a, input [69:0] d, output [69:0] o0_0, output [69:0] o0_1, output [69:0] o0_2, output [69:0] o1_0, output [69:0] o1_1, output [69:0] o1_2);
 mcase_1800060050 #(2) u0(.clk, .a, .x(70'd20), .y0(o0_0), .y1(o0_1), .y2(o0_2));
 mcase_1800060050 #(1) u1(.clk, .a, .x(d), .y0(o1_0), .y1(o1_1), .y2(o1_2));
endmodule
