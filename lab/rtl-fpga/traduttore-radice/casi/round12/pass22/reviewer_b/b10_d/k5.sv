module c #(parameter P=0, parameter type T=logic [3:0])(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module d #(parameter type T=logic [3:0])(input [7:0] a, output [7:0] o); c #(.P(T'(9)),.T(T)) u(a,o); endmodule
module t(input clk, input [7:0] a, output [7:0] y); d #(logic [7:0]) u(a,y); endmodule
