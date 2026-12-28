module t(input clk, input en, input [3:0] d, output logic [7:0] o); logic [7:0] w; initial w[7:4] = 4'hd; assign w[3:0] = d; assign o = w; endmodule
