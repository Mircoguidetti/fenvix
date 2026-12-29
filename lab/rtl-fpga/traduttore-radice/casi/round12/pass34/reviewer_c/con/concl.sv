module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] p; always @(posedge clk) {p, q[a[2:0]], q[7]} <= a + b; assign w=p;
endmodule
