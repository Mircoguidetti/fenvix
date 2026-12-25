module dv #(parameter bit SAME = 0)(input clk, input [7:0] a, b, output logic [7:0] y);
 always_ff @(posedge clk) y <= a / (SAME ? a : b);
endmodule
module e3(input clk, input [7:0] a, b, output [7:0] y, z);
 dv #(1) u(clk, a, b, y); dv #(0) v(clk, a, b, z);
endmodule
