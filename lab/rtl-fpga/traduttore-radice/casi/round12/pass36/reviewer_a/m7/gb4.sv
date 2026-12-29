module gb4(input logic clk, input logic [7:0] a, b, output logic [7:0] q); wire [7:0] t; assign #1 t = a ^ b; always @(posedge clk) q <= #1 t; endmodule
