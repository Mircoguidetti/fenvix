// c7 parameter of an instance, width taken from a signal
module c #(parameter int W = 8)(input [7:0] p, output [7:0] o); assign o = p + W; endmodule
module t(input [7:0] a, output [7:0] g, h); localparam int unsigned N = 5; c #(.W(type(N)'(N - 1))) u(a, g); assign h = a + 4; endmodule
