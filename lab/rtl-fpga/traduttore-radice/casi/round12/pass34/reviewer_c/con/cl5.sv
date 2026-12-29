module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) {q[a[2:0]], q[b[2:0]]} <= {en, !en}; assign w=0;
endmodule
