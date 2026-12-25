module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q = 1; assign q = en & f; wire w = q ^ f; logic [7:0] k = 1; always_ff @(negedge w) k <= k + 1; assign o = k; assign o2 = 0;
endmodule
