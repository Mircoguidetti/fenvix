module md11(input clk, input [7:0] a, b, output logic [7:0] y);
 wire [7:0] w = 8'hff; assign w = a & b;
 always_ff @(posedge clk) y <= y + w;
endmodule
