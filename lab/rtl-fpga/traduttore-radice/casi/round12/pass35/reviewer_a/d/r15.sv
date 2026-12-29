module t(input clk, input a, input b, output reg [3:0] q); wire x; assign x = a & b; reg y; always @(x or b) y = x ^ b; always @(posedge y) q<=q+1; endmodule
