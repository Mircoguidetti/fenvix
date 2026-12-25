module sd_priority(input clk, input [15:0] r, output [15:0] g); wire [15:0] h; assign h = {h[14:0] | r[14:0], 1'b0}; assign g = r & ~h; endmodule
