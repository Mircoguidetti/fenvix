// t9 cast to a type of $bits, logic
module c #(parameter logic [15:0] P = 0)(input [7:0] a, output [15:0] o); assign o = a ^ P; endmodule
module t(input [7:0] a, output [15:0] g, h); localparam logic signed [7:0] M = 100; c #(.P(type(M)'(M) + 8'd200)) u(a, g); assign h = 16'(a) ^ 300; endmodule
