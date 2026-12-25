module hh9(input clk, en, input [7:0] a, output logic [7:0] y); logic [7:0] w = 8'd4; wire [7:0] v = w; assign y = v; initial w = a; endmodule
