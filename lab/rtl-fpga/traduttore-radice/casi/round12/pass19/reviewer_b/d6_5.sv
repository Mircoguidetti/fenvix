
module kr #(parameter logic [0:3] C = 0)(input a, output [3:0] o); assign o = C; endmodule
module t_o5(input clk, input a, output logic [3:0] y1, e1); kr #('{1'b1, 1'b0, 1'b0, 1'b0}) k(a, y1); assign e1 = 4'b1000; endmodule
