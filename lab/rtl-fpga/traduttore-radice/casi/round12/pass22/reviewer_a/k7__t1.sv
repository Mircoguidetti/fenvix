// t1
module c #(parameter logic [7:0] P = 0)(input [7:0] a, output [7:0] o); assign o = a ^ P; endmodule
module t(input [7:0] a, output [7:0] g, h); localparam logic signed [7:0] M = -5; c #(.P(type(M)'(3))) u(a, g); assign h = a ^ 3; endmodule
