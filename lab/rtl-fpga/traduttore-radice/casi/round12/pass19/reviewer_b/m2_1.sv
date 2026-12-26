
module kn #(parameter P = 1)(output [15:0] o); assign o = {P, 1'b1}; endmodule
module t_l7(input clk, input a, output [15:0] y1, e1, y2, e2); kn #(.P(4'd3)) k(y1); assign e1 = 7; localparam L = 3'd5; kn #(.P(L)) k2(y2); assign e2 = 11; endmodule
