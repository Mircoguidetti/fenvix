
module kr #(parameter logic [1:0][1:0][3:0] C = 0)(input a, output [15:0] o); assign o = C; endmodule
module t_o6(input clk, input a, output logic [15:0] y1, e1); kr #(.C('{default: 4'd5})) k(a, y1); assign e1 = 16'h5555; endmodule
