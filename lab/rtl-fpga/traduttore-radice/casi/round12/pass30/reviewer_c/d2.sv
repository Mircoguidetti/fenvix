module lf(input clk, input [3:0] a, input wire [3:0] p1 = '1, input logic [3:0] p2 = 3, output logic [3:0] y0);
 always_ff @(posedge clk) if (|p1) y0 <= p2 + a;
endmodule
module mf(input clk, input [3:0] a, input logic [3:0] x = '1, output logic [3:0] y0);
 logic [3:0] w; assign w = x; lf u(.clk, .a, .p1(w), .y0);
endmodule
module d2(input clk, input [3:0] a, output [3:0] o0, o1);
 mf u(.clk, .a, .x(4'd4), .y0(o0)); mf v(.clk, .a, .y0(o1));
endmodule
