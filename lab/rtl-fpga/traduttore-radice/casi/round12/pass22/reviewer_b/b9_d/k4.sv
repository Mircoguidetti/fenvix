module c #(parameter P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); typedef logic [3:0][1:0] st; c #(.P(st'(8'd9))) u(a,y); endmodule
