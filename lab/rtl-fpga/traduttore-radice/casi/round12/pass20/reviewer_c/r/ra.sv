module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_ra(input clk, input a, output [15:0] o); localparam [7:0] K = 200; c #(.P(K + 8'(100))) u(o); endmodule
