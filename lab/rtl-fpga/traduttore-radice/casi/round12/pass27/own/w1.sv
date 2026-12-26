//C clk=2
module w1(input clk, input [94:0] a, input signed [31:0] c, output o0, output [32:0] o1, output o2, output [63:0] o3);
assign o0 = !(a[c +: 33]); assign o1 = a[c +: 33]; assign o2 = |a[c +: 33]; assign o3 = {c, 16'shffff} - !(a[c +: 33]);
endmodule
