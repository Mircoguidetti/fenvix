module t_u3(input signed [3:0] d, output ok); localparam logic [7:0] SPECIAL = 8'h0c; assign ok = d inside {SPECIAL, 8'h01}; endmodule //S d=12;d=1 //O ok //W 1 1
