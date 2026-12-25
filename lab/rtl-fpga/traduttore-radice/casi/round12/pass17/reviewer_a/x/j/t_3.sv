module t_3(input clk, input [3:0] a, output o); localparam logic [3:0] T = 4'b1x00; assign o = a inside {T, 4'd2}; endmodule
