module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg c2; always @(posedge clk) c2 <= ~c2; always @(posedge c2) q <= a; assign w=c2;
endmodule
