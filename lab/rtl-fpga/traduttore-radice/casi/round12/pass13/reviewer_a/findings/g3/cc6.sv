module cc6(input clk, input [7:0] a, output logic [7:0] q);
 parameter EN = 0; wire [7:0] w; assign w = EN ? a : 8'd0; assign w = a + 1; always_ff @(posedge clk) q <= w ^ a;
endmodule
