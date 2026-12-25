module t_j1(input [7:0] v, output logic z); localparam logic [7:0] C [2] = '{8'h0f, 8'h03}; assign z = v inside {C}; endmodule //S v=3;v=1 //O z //W 1 0
