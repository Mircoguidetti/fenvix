//C clk=2
module lcase_1800060061 #(parameter logic [32:0] D = 3)(input clk, input [3:0] a, input wire [32:0] p0 = ~D, input wire [32:0] p1 = '1, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 always_latch if (p0[0]) y0 = p0;
 always @(posedge clk or posedge p0[0]) if (p0[0]) y1 <= 0; else y1 <= a;
 always @(posedge clk or posedge p1[0]) if (p1[0]) y2 <= 0; else y2 <= a;
endmodule
module mcase_1800060061 #(parameter logic [32:0] D = 5)(input clk, input [3:0] a, input logic [32:0] x = D + 33'd1, output logic [32:0] y0, output logic [32:0] y1, output logic [32:0] y2);
 logic [32:0] w; assign w = x; lcase_1800060061 #(D) u(.clk, .a, .p0(w), .y0, .y1, .y2);
endmodule
module case_1800060061(input clk, input [3:0] a, input [32:0] d, output [32:0] o0_0, output [32:0] o0_1, output [32:0] o0_2);
 mcase_1800060061 #(2) u0(.clk, .a, .x(d), .y0(o0_0), .y1(o0_1), .y2(o0_2));
endmodule
