module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rk(input clk, input a, output [15:0] o); localparam [15:0] K = 16'h64c8; c #(.P(K[7:0] + K[15:8])) u(o); endmodule
