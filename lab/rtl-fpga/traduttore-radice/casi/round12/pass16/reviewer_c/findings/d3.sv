module d3(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 wire [7:0] w; sub u1(a[7:0], w); sub u2(d, w);
 assign o = w;
endmodule
module sub(input [7:0] i, output [7:0] y); assign y = i + 1;
endmodule
