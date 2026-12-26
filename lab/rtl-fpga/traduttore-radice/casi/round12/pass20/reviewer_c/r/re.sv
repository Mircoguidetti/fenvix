module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_re(input clk, input a, output [15:0] o); typedef logic [7:0] b; localparam b K = 200; c #(.P(K + b'(100))) u(o); endmodule
