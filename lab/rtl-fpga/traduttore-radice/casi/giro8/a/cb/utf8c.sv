/* é */
module utf8c(input clk, input [3:0] a, output reg [3:0] q); // 计数器 ©
always @(posedge clk) q <= a + 1;
endmodule
