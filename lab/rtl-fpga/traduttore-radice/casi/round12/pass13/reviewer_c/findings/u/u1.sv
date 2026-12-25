module u1(input clk, input [7:0] a, output logic [7:0] q);
  wire [7:0] w; wire [7:0] k = 0; assign w = k; assign w = a;
  always_ff @(posedge clk) q <= w;
endmodule
