module cc5(input clk, input [7:0] a, output logic [7:0] q);
 wire [7:0] w; assign w = 8'd0; assign w = 8'd0; always_ff @(posedge clk) q <= w ^ a;
endmodule
