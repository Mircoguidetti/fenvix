//C clk=2
module lcase_404968337 #(parameter logic [32:0] D = 3)(input clk, input [3:0] a, input logic [32:0] p0 = '0, input wire [32:0] p1 = '1, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 always_latch if (p1[0]) y0 = p0 ^ p1;
 always @(p1) y1 = p1;
 always_comb begin y2 = p1 ^ p0; if (a[1]) y2 = a; end
endmodule
module mcase_404968337 #(parameter logic [32:0] D = 5)(input clk, input [3:0] a, input logic [32:0] x = '0, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 logic [32:0] w; assign w = x; lcase_404968337 #(D) u(.clk, .a, .p0(~x), .p1(x), .y0, .y1, .y2);
endmodule
module case_404968337(input clk, input [3:0] a, input [32:0] d, output [32:0] o0_0, output [32:0] o0_1, output [32:0] o0_2);
 mcase_404968337 #('1) u0(.clk, .a, .y0(o0_0), .y1(o0_1), .y2(o0_2));
endmodule
