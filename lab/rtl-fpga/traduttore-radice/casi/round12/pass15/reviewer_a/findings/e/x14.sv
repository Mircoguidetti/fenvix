module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] sh[4]; always_ff @(posedge clk) sh <= '{d, sh[0], sh[1], sh[2]}; assign o=sh[3]; endmodule
