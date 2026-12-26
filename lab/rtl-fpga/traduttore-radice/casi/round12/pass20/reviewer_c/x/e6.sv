module c #(parameter W = 200)(input [7:0] a, output o, p); assign o = a < W + 100 - 1; assign p = (W + 8'd100) > a; endmodule
module t_e6(input clk, input [7:0] a, output o, p); localparam [7:0] K = 200; c #(.W(K)) u(a, o, p); endmodule
