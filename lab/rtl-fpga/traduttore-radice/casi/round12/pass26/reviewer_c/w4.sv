module w4(input clk, input [7:0] a, input [2:0] n, input [63:0] b, output [31:0] y0, y1, y2, y3, y4, y5, output [63:0] y6, y7);
assign y0 = $countones(b); assign y1 = $onehot(a); assign y2 = $onehot0(b); assign y3 = $clog2(b); assign y4 = $clog2(a); assign y5 = $isunknown(a); assign y6 = $countones({a, b}); assign y7 = $clog2({a, b});
endmodule
