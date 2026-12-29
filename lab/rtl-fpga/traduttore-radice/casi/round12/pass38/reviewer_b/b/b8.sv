module b8(input clk, input clk2, input [3:0] d, output logic [3:0] q, output y, output z, output x); always_ff @(posedge clk) q <= d; assign y = clk ^ clk2; assign z = ~clk; assign x = clk & clk2;
endmodule
