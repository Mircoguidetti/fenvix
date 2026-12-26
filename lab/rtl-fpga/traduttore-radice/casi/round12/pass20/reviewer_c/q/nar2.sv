module c #(parameter logic [15:0] P [2] = '{0, 0})(output [31:0] o); assign o = {P[0], P[1]}; endmodule
module t_nar2(input clk, input a, output [31:0] o); localparam [7:0] K = 8'd200; c #(.P('{K + 8'd100, 8'd3})) u0(o); endmodule
