module t_2(input clk, input [3:0] a, output o); localparam logic [3:0] T [2] = '{4'b1?00, 4'd2}; assign o = a inside {T}; endmodule
