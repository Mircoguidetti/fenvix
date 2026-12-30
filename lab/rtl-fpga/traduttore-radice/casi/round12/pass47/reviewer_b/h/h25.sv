module h25(input logic clk, input logic [7:0] a, output logic [7:0] y); wire [7:0] t; assign t[3:0] = a[7:4], t[7:4] = t[3:0] ^ a[3:0]; always_ff @(posedge clk) y <= t; endmodule
