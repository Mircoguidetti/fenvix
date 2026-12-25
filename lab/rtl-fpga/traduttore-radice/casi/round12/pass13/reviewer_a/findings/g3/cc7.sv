module cc7(input clk, input [7:0] a, output logic [7:0] q);
 wire [7:0] w; wire e = 0; assign w = {8{e}} & a; assign w = a + 1; always_ff @(posedge clk) q <= w ^ a;
endmodule
