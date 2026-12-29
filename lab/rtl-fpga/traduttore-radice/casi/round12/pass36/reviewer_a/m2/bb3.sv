module bb3(input logic clk, input logic [3:0] a, output logic [3:0] q); wire [3:0] w; assign w[1:0]=a[3:2], w[3:2]=a[1:0]; always_ff @(posedge clk) q<=w; endmodule
