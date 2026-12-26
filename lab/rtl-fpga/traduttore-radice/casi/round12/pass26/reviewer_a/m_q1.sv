module q1(input clk, input [1:0] a, input [15:0] d, output logic q); logic [3:0][3:0] t; always_ff @(posedge clk) t <= d; assign q = t[a][3]; endmodule
