module t(input clk, input signed [2:0] n, input [1:0] d, output logic [1:0] q); logic [7:-8] z; assign z = {8{d}}; always_ff @(posedge clk) q <= z[n]; endmodule
