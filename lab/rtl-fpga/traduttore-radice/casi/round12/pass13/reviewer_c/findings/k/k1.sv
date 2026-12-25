module k1(input clk, input [7:0] a, input [1:0] s, output logic [7:0] q);
  wire [7:0] t [4]; assign t[0] = 8'd1; assign t[1] = 8'd2; assign t[2] = a; assign t[3] = 8'd7;
  always_ff @(posedge clk) q <= t[s];
endmodule
