module t(input clk, input en, input [3:0] d, output logic [7:0] o); struct packed {logic [3:0] ver, x;} w; initial w.ver = 4'd3; always_ff @(posedge clk) w.x <= d; assign o = w; endmodule
