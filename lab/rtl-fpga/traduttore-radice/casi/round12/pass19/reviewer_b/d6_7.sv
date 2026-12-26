
module kr #(parameter logic [0:3][3:0] C = 0)(input a, output [15:0] o); assign o = C; endmodule
module t_o7(input clk, input a, output logic [15:0] y1, e1); kr #(.C('{4'd1, 4'd2, 4'd3, 4'd4})) k(a, y1); assign e1 = 16'h1234; endmodule
