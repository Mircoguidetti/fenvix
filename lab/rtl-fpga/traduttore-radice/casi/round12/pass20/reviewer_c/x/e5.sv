module c #(parameter W = 8)(input [7:0] a, output [15:0] o, output [15:0] p); assign o = {4'd3, W, a[3:0]}; assign p = {W + W}; endmodule
module t_e5(input clk, input [7:0] a, output [15:0] o, p); localparam [3:0] K = 8; c #(.W(K)) u(a, o, p); endmodule
