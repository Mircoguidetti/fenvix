
module kr #(parameter logic [0:3] C [2] = '{0, 0})(input a, output [3:0] o); assign o = C[a]; endmodule
module t_o3(input clk, input a, output logic [3:0] y1, e1); kr #(.C('{'{1, 0, 0, 0}, '{1, 1, 0, 0}})) k(a, y1); assign e1 = a ? 4'b1100 : 4'b1000; endmodule
