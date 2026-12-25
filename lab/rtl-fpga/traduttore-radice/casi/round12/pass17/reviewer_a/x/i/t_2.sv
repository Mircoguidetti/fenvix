module t_2(input clk, input [3:0] a, output o); localparam logic [3:0] T [3] = '{4'd1, 4'd5, 4'd9}; assign o = a inside {T}; endmodule
