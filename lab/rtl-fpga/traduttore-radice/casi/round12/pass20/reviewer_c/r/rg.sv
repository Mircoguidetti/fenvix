module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rg(input clk, input a, output [15:0] o); localparam logic [7:0] T [2] = '{8'd200, 8'd100}; c #(.P(T[0] + T[1])) u(o); endmodule
