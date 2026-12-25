module t(input clk, input [7:0] d, output logic [7:0] o); logic [3:0][7:0] sh; always_ff @(posedge clk) sh <= {sh[2:0], d}; assign o = sh[3] ^ sh[1:0][1]; endmodule
