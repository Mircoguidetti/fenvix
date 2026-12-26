module lf(input clk, input [3:0] a, input wire [3:0] p1 = '1, output logic [3:0] y0);
 always_ff @(posedge clk) if (|p1) y0 <= a;
endmodule
module e2(input clk, input [3:0] a, output [3:0] o1);
 logic [3:0] w; wire [3:0] x = '1; assign w = x; lf u(.clk, .a, .p1(w), .y0(o1));
endmodule
