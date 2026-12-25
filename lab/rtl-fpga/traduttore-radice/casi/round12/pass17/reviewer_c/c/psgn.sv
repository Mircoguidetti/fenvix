module t(input [3:0] a, output y, z); parameter signed P = 8'hff; localparam signed [3:0] Q = 4'hf; assign y = P < 0; assign z = Q < $signed(a); endmodule
