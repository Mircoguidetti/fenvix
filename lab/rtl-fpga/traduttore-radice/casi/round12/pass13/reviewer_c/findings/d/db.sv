module db(input clk, input [3:0] a, output logic [3:0] y);
  wire [3:0] w; assign w[1:0] = a[1:0]; 
  always_ff @(posedge clk) y <= y + w;
endmodule
