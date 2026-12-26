module lf(input clk, input [3:0] a, input wire [3:0] p1, input logic [3:0] p2 = 3, output logic [3:0] y0);
 always_ff @(posedge clk) if (|p1) y0 <= p2 + a;
endmodule
module d1(input clk, input [3:0] a, output [3:0] o0, o1);
 lf u(.clk, .a, .p1(4'd4), .y0(o0));
 lf v(.clk, .a, .p1(4'hf), .y0(o1));
endmodule
