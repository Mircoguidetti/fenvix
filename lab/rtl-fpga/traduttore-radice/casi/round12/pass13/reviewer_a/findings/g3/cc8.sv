module cc8(input clk, input [7:0] a, output logic [7:0] q);
 wire [7:0] w; assign w = 8'bz; assign w = a + 1; always_ff @(posedge clk) q <= w ^ a;
endmodule
