module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire signed [3:0] sa=a, sb=b; assign w = sa * sb; always @(posedge clk) q <= sa / 3 + (sb % 5) + (sa >>> 1);
endmodule
