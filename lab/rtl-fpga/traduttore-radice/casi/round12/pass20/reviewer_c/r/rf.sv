module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rf(input clk, input a, output [15:0] o); localparam [7:0] K = 200; localparam [3:0][7:0] T = {8'd1, 8'd2, 8'd3, 8'd100}; c #(.P(K + T[0])) u(o); endmodule
