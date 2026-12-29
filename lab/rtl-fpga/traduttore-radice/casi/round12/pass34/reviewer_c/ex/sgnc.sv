module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire signed [3:0] sa=a; assign w = sa < b; always @(posedge clk) q <= (sa < -2) + (sa > $signed(b)) + (-sa);
endmodule
